FROM python:3.12-slim

ARG LITELLM_VERSION=1.81.0

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Gepinnte Installation von LiteLLM Proxy + striktes Entfernen proprietärer Pakete
RUN pip install --no-cache-dir \
    "litellm[proxy]==${LITELLM_VERSION}" \
    "prometheus-client>=0.20.0" && \
    pip uninstall -y litellm-enterprise || true

# Build-Time-Compliance-Gate: Build schlägt fehl, falls litellm_enterprise vorhanden ist
RUN python -c "import importlib.util, sys; \
    assert importlib.util.find_spec('litellm_enterprise') is None, 'FEHLER: Proprietäres litellm_enterprise gefunden!'; \
    print('OK: 100% MIT-Clean LiteLLM Build verifiziert.')"

# Non-Root User für Container-Hardening
RUN useradd -m -u 10001 gateway
USER gateway

WORKDIR /app
EXPOSE 4000

CMD ["litellm", "--config", "/app/config.yaml", "--host", "0.0.0.0", "--port", "4000"]

