FROM node:24-slim

ARG WORKFORCE_REPO=https://github.com/paperclipai/paperclip.git
ARG WORKFORCE_REF=master
ARG BRAND_NAME="Open Intelligence Workforce"

RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates curl python3 make g++ && \
    rm -rf /var/lib/apt/lists/* && \
    corepack enable

# Rust-Toolchain: paperclip-runner baut das native runnerd-Binary per cargo
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable
ENV PATH="/root/.cargo/bin:${PATH}"

WORKDIR /app

# Gepinnter Clone aus dem MIT-Upstream-Repository
RUN git clone --depth 1 --branch "${WORKFORCE_REF}" "${WORKFORCE_REPO}" .

# Abhängigkeiten installieren & bauen
RUN pnpm install --frozen-lockfile || pnpm install
RUN pnpm build

# Offizielles self-contained Runtime-Bundle (Paperclip-Dockerfile-Pattern):
# löst die source-first Workspace-Exports (src/*.ts) deterministisch auf.
RUN pnpm --filter @paperclipai/server build:runtime \
    && test -f server/dist-runtime/index.mjs

# White-Label Metadaten + offizielle Container-Runtime-Konfiguration
# (authenticated/private = LAN-Zugriff mit Login, s. paperclip doc/DOCKER.md)
ENV APP_BRAND_NAME="${BRAND_NAME}" \
    NODE_ENV=production \
    PORT=3100 \
    HOST=0.0.0.0 \
    SERVE_UI=true \
    PAPERCLIP_DEPLOYMENT_MODE=authenticated \
    PAPERCLIP_DEPLOYMENT_EXPOSURE=private \
    PAPERCLIP_PUBLIC_URL=http://localhost:3103

# Paperclip-State liegt unter os.homedir()/.paperclip — HOME auf das Volume
# legen (offizielles Image macht das per usermod -d /paperclip node)
RUN mkdir -p /paperclip
ENV HOME=/paperclip

EXPOSE 3100

CMD ["node", "server/dist-runtime/index.mjs"]

