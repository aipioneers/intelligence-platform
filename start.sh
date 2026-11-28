#!/usr/bin/env bash
set -euo pipefail

MODE="${1:-open}"
GPU_FLAG="${2:-}"

if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "[INFO] .env aus .env.example erstellt."
fi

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

# Build & Start
docker compose ${PROFILE_ARGS} up -d --build

# Lokales Standardmodell in Ollama laden (falls noch nicht vorhanden)
source .env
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

