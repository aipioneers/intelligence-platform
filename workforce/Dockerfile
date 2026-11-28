FROM node:22-slim

ARG WORKFORCE_REPO=https://github.com/paperclipai/paperclip.git
ARG WORKFORCE_REF=master
ARG BRAND_NAME="Open Intelligence Workforce"

RUN apt-get update && apt-get install -y --no-install-recommends \
    git ca-certificates curl python3 make g++ && \
    rm -rf /var/lib/apt/lists/* && \
    corepack enable

WORKDIR /app

# Gepinnter Clone aus dem MIT-Upstream-Repository
RUN git clone --depth 1 --branch "${WORKFORCE_REF}" "${WORKFORCE_REPO}" .

# Abhängigkeiten installieren & bauen
RUN pnpm install --frozen-lockfile || pnpm install
RUN pnpm build || true

# White-Label Metadaten für Laufzeit-Branding
ENV APP_BRAND_NAME="${BRAND_NAME}" \
    NODE_ENV=production \
    PORT=3100 \
    HOST=0.0.0.0

EXPOSE 3100

# Standard-Startbefehl (fällt sauber auf dev/start zurück, falls Skriptname variiert)
CMD ["sh", "-c", "pnpm start --host 0.0.0.0 --port 3100 || pnpm --filter @paperclipai/server start"]

