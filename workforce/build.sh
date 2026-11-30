#!/usr/bin/env bash
# Open Intelligence Workforce — Image-Build (zweistufig)
#
# Warum zweistufig: Der UI-Build (vite/rolldown) scheitert im BuildKit-Worker
# unter RAM-Druck (16-GB-VM geteilt; OOM-Kills belegt via dmesg), läuft aber
# zuverlässig in der regulären Container-Runtime. Deshalb:
#   1. docker build  → Install-Image (Clone + Overlay + pnpm install)
#   2. Container     → pnpm -r --sequential build + server build:runtime
#   3. docker commit → finales Image mit ENV/CMD/Labels
#
# Labels OI_UPSTREAM_COMMIT / OI_OVERLAY_MD5 / OI_FAVICONS_MD5 erlauben
# start.sh, das Image auf Frische zu prüfen.
set -euo pipefail

cd "$(dirname "$0")/.."   # Repo-Root (damit brand/ + workforce/ erreichbar sind)

IMAGE="${1:-intelligence-platform-workforce:latest}"

# Speicher-Vorabcheck: der Build braucht ~5-6 GB Peak (cargo + tsc + rolldown).
# Die VM teilt sich mit anderen Workloads (k8s, Ollama, ...) — bei zu wenig
# freiem RAM globaler OOM-Kill (exit 137) mitten im Build.
AVAIL_KB="$(docker run --rm --entrypoint sh "$IMAGE" -c 'awk "/MemAvailable/{print \$2}" /proc/meminfo' 2>/dev/null || echo 0)"
# Fallback: Install-Image-Tag existiert evtl. noch nicht beim ersten Lauf
[ "${AVAIL_KB:-0}" -lt 1 ] && AVAIL_KB="$(docker run --rm --entrypoint sh node:24-slim -c 'awk "/MemAvailable/{print \$2}" /proc/meminfo' 2>/dev/null || echo 999999999)"
# ~8 GB Minimum: der server-tsc-Schritt braucht ~7 GB Heap (gemessen via dmesg-OOM),
# dazu cargo/cargo-Link und Overhead. Der OI-Stack selbst sollte während des
# Builds gestoppt sein (./start.sh down bzw. compose stop).
if [ "$AVAIL_KB" -lt 8388608 ]; then
  echo "[workforce-build] ABBRUCH: nur $((AVAIL_KB / 1024)) MB frei, ~8 GB nötig." >&2
  echo "[workforce-build] OI-Stack stoppen (./start.sh down) und/oder andere Workloads" >&2
  echo "[workforce-build] (k8s-Pods, renge, Ollama-Modelle) pausieren, dann erneut ausführen." >&2
  exit 1
fi

# Disk-Vorabcheck: Install-Image + Commit brauchen ~15 GB Platz auf der
# Docker-Disk (ENOSPC beim Layer-Export bricht Builds stumm ab und kann
# bestehende Images via GC-Druck verlieren — 2026-11-30 erlebt).
DISK_FREE_KB="$(docker run --rm --entrypoint sh node:24-slim -c 'df -k / | awk "NR==2{print \$4}"' 2>/dev/null || echo 0)"
if [ "${DISK_FREE_KB:-0}" -ge 1 ] && [ "$DISK_FREE_KB" -lt 15728640 ]; then
  echo "[workforce-build] ABBRUCH: nur $((DISK_FREE_KB / 1024 / 1024)) GB Docker-Disk frei, ~15 GB nötig." >&2
  echo "[workforce-build] Platz machen: docker builder prune -af && docker image prune -af" >&2
  echo "[workforce-build] (Vorsicht: prune löscht Images ohne Container — zuerst workforce stoppen + altes Image entfernen, wenn es noch gebraucht wird.)" >&2
  exit 1
fi

echo "[workforce-build] 1/4 Install-Image bauen ($IMAGE.install)..."
docker build \
  --build-arg WORKFORCE_REPO="${WORKFORCE_REPO:-https://github.com/paperclipai/paperclip.git}" \
  --build-arg WORKFORCE_REF="${WORKFORCE_REF:-master}" \
  -f workforce/Dockerfile -t "${IMAGE%.latest}.install" .

echo "[workforce-build] 2/4 Build-Container starten..."
# "sleep infinity" als PID 1: das Install-Image hat sonst node-REPL als CMD und
# exitet sofort (EOF auf geschlossenem stdin) — dann ist der Container beim
# docker exec schon tot.
CID="$(docker create "${IMAGE%.latest}.install" sleep infinity)"
trap 'docker rm -f "$CID" >/dev/null 2>&1 || true' EXIT
docker start "$CID" >/dev/null

echo "[workforce-build] 3/4 pnpm-Build im Container (sequenziell, ~10 min)..."
# CARGO_BUILD_JOBS=1: flacherer RAM-Peak beim Rust-Link.
# WICHTIG: Kein NODE_OPTIONS-Heap-Cap — der UI-Build braucht >3 GB JS-Heap
# (Upstream selbst setzt 4096). Der sequenzielle Build hält den Peak auf
# einen großen Verbraucher zur Zeit (paralleles pnpm -r build OOM-killt
# tsc mit ~6.8 GB RSS auf der geteilten 16-GB-VM).
#
# Historie (2026-11-30): Ein altes Install-Image (falscher Upstream-Commit,
# Overlay-Reste ohne Quote-State-Machine) hatte assignIcon={Paperclip} in
# ui/src/pages/AgentDetail.tsx zu ungültigem JSX ersetzt → vite brach mit
# "8760 modules transformed" + sw.js ENOENT ab. Ursache war der defekte
# gebackene State, kein BuildKit-/Heap-Problem. build.sh prüft über die
# Labels (OI_UPSTREAM_COMMIT/OI_OVERLAY_MD5) die Frische; WORKFORCE_REF
# MUSS exportiert sein, sonst wird master statt des Pins geklont.
docker exec -e CARGO_BUILD_JOBS=1 "$CID" bash -lc '
  set -euo pipefail
  cd /app
  rm -rf /root/.cargo/registry /root/.cargo/git
  pnpm run preflight:workspace-links
  pnpm -r --sequential build
  pnpm --filter @paperclipai/server build:runtime
  test -f server/dist-runtime/index.mjs
  echo "[workforce-build] Build vollständig."
'

echo "[workforce-build] 4/4 Commit als finales Image..."
UPSTREAM_COMMIT="$(docker exec "$CID" git -C /app rev-parse HEAD)"
OVERLAY_MD5="$(md5 -q brand/overlay.sh 2>/dev/null || md5sum brand/overlay.sh | cut -d' ' -f1)"
FAVICON_MD5="$(cat brand/favicons/* | md5 -q 2>/dev/null || cat brand/favicons/* | md5sum | cut -d' ' -f1)"

docker commit \
  --change 'ENV NODE_ENV=production' \
  --change 'ENV PORT=3100' \
  --change 'ENV HOST=0.0.0.0' \
  --change 'ENV SERVE_UI=true' \
  --change 'ENV PAPERCLIP_DEPLOYMENT_MODE=authenticated' \
  --change 'ENV PAPERCLIP_DEPLOYMENT_EXPOSURE=private' \
  --change 'ENV PAPERCLIP_PUBLIC_URL=http://localhost:3103' \
  --change 'ENV HOME=/paperclip' \
  --change 'EXPOSE 3100' \
  --change 'CMD ["node","server/dist-runtime/index.mjs"]' \
  --change "LABEL OI_UPSTREAM_COMMIT=${UPSTREAM_COMMIT}" \
  --change "LABEL OI_OVERLAY_MD5=${OVERLAY_MD5}" \
  --change "LABEL OI_FAVICONS_MD5=${FAVICON_MD5}" \
  "$CID" "$IMAGE" >/dev/null

echo "[workforce-build] Fertig: $IMAGE (upstream ${UPSTREAM_COMMIT:0:9}, overlay ${OVERLAY_MD5:0:8})"
