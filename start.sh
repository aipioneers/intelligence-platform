#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-open}"
GPU_FLAG="${2:-}"

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "[INFO] .env aus .env.example erstellt."
fi
source .env

case "$MODE" in
  open)
    export EDITION="open"
    export BRAND_NAME="Open Intelligence"
    PROFILE_ARGS="--profile open"
    ;;
  enterprise)
    export EDITION="enterprise"
    export BRAND_NAME="Enterprise Intelligence"
    PROFILE_ARGS="--profile enterprise"
    ;;
  down)
    docker compose --profile open --profile enterprise --profile gpu down
    exit 0
    ;;
  *)
    echo "Nutzung: ./start.sh [open|enterprise|down] [--gpu]"
    exit 1
    ;;
esac

if [[ "$GPU_FLAG" == "--gpu" ]]; then
  PROFILE_ARGS="${PROFILE_ARGS} --profile gpu"
fi

echo "============================================================"
echo " Starte ${BRAND_NAME} (EDITION=${EDITION})"
echo "============================================================"

# Workforce-Image auf Frische prüfen (Upstream-Commit + Overlay/Assets).
# Der Workforce-Build läuft zweistufig (workforce/build.sh: BuildKit-Install +
# sequentieller pnpm-Build im Container + docker commit mit Labels) — daher
# kein --build für den workforce-Service in compose.
WF_IMAGE="intelligence-platform-workforce:latest"
need_wf_build=0
if ! docker image inspect "$WF_IMAGE" >/dev/null 2>&1; then
  need_wf_build=1
else
  img_commit="$(docker inspect --format '{{index .Config.Labels "OI_UPSTREAM_COMMIT"}}' "$WF_IMAGE" 2>/dev/null || true)"
  img_overlay="$(docker inspect --format '{{index .Config.Labels "OI_OVERLAY_MD5"}}' "$WF_IMAGE" 2>/dev/null || true)"
  cur_overlay="$(md5 -q brand/overlay.sh 2>/dev/null || md5sum brand/overlay.sh | cut -d' ' -f1)"
  if [ "$cur_overlay" != "$img_overlay" ]; then
    need_wf_build=1
  else
    cur_commit="$(git ls-remote "${WORKFORCE_REPO:-https://github.com/paperclipai/paperclip.git}" "refs/heads/${WORKFORCE_REF:-master}" 2>/dev/null | cut -d' ' -f1 || true)"
    if [ -n "$cur_commit" ] && [ "$cur_commit" != "$img_commit" ]; then
      need_wf_build=1
    fi
  fi
fi
if [ "$need_wf_build" = "1" ]; then
  echo "[INFO] Workforce-Image wird neu gebaut (fehlend oder Upstream/Overlay geändert)..."
  bash workforce/build.sh
fi

# Build & Start
docker compose ${PROFILE_ARGS} up -d --build

# Lokales Standardmodell in Ollama laden (falls noch nicht vorhanden)
MODEL="${LOCAL_OLLAMA_MODEL:-qwen2.5:3b}"
echo "[INFO] Prüfe lokales Modell '${MODEL}' in Ollama..."
docker compose exec -T engine-ollama ollama pull "${MODEL}" || true

echo ""
echo "Alle Container gestartet! Endpunkte:"
echo "  - Open Intelligence Gateway:    http://localhost:4000"
echo "  - Open Intelligence Workforce:  http://localhost:3103"
echo "  - Open Intelligence Chat:       http://localhost:3080"
echo "  - Open Intelligence Knowledge:  http://localhost:8001/docs"
echo "  - Open Intelligence Connect:    http://localhost:8002/docs"
echo "  - Open Intelligence Engine:     localhost:11435 (Ollama, kein UI)"
if [[ "$MODE" == "enterprise" ]]; then
  echo "  - Enterprise Intelligence Guard (PII Proxy):    http://localhost:8003/docs"
  echo "  - Enterprise Intelligence Identity (Keycloak):  http://localhost:8080  (admin / admin_change_me)"
  echo "  - Enterprise Intelligence Observe (Prometheus): http://localhost:9090"
  echo "  - Enterprise Intelligence Observe (Grafana):    http://localhost:3001  (admin / admin_change_me)"
fi
echo ""
echo "Führe jetzt './verify_stack.sh ${MODE}' aus, um alle Dienste Ende-zu-Ende zu testen."

