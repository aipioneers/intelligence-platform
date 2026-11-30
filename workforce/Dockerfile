# Open Intelligence Workforce — Install-Stage
# Klonen, White-Label-Overlay, Abhängigkeiten. Das eigentliche Build (pnpm -r)
# läuft NICHT hier, sondern in workforce/build.sh (sequenziell im regulären
# Container-Runtime-Container + docker commit): auf der geteilten 16-GB-VM
# hält das den RAM-Peak kontrolliert und erlaubt Frische-Labels am finalen
# Image. (Historie: ein altes Install-Image mit defektem Overlay-State brach
# den UI-Build mit "8760 Module + sw.js ENOENT" — Ursache war der State,
# nicht der BuildKit-Worker.)
FROM node:24-slim

ARG WORKFORCE_REPO=https://github.com/paperclipai/paperclip.git
ARG WORKFORCE_REF=master

RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates curl python3 make g++ && \
    rm -rf /var/lib/apt/lists/* && \
    corepack enable

# Rust-Toolchain: paperclip-runner baut das native runnerd-Binary per cargo
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable
ENV PATH="/root/.cargo/bin:${PATH}"

# Korruptes/gebackenes Cargo-Registry löschen (abgebrochene Downloads hinterlassen
# "File exists (os error 17)"-Zustände); frischer Download pro Build ist verlässlich.
RUN rm -rf /root/.cargo/registry /root/.cargo/git

WORKDIR /app

# Gepinnter Clone aus dem MIT-Upstream-Repository.
# WORKFORCE_REF kann ein Branch-Name ODER ein exakter Commit-SHA sein
# (Pinning auf einen verifizierten Stand schützt vor Upstream-Buildbrüchen).
RUN git clone --depth 1 --branch master "${WORKFORCE_REPO}" . \
    && ( git checkout -q "${WORKFORCE_REF}" 2>/dev/null \
         || { git fetch -q --depth 1 origin "${WORKFORCE_REF}" && git checkout -q FETCH_HEAD; } ) \
    && git log --oneline -1

# Abhängigkeiten installieren (Retry-Toleranz für instabile Netze)
RUN --mount=type=cache,target=/root/.cache/node \
    --mount=type=cache,target=/root/.local/share/pnpm \
    pnpm install --frozen-lockfile --fetch-retries=5 --fetch-retry-mintimeout=10000 --fetch-retry-maxtimeout=60000 \
    || pnpm install --fetch-retries=5 --fetch-retry-mintimeout=10000 --fetch-retry-maxtimeout=60000

# Open Intelligence White-Label Overlay (UI-Chrome; bricht sichtbar bei Upstream-Drift).
# WICHTIG: erst NACH pnpm install — der Global-Pass braucht esbuild aus
# node_modules als Parse-Schutz (fail-closed). Vor dem Install würde der Schutz
# still ausfallen und defekte Dateien gebacken (Root Cause 8760-Module-Fehler,
# 2026-11-30: assignIcon={Paperclip} → ungültiges JSX in AgentDetail.tsx).
COPY brand/overlay.sh /tmp/overlay.sh
RUN bash /tmp/overlay.sh
COPY brand/favicons/ /app/ui/public/
