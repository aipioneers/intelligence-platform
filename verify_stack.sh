#!/usr/bin/env bash
set -euo pipefail

source .env
MODE="${1:-open}"

echo "=== 1. Health-Checks ==="
curl -sf http://localhost:8001/health && echo ""
curl -sf http://localhost:8002/health && echo ""
curl -sf -H "Authorization: Bearer ${GATEWAY_MASTER_KEY}" http://localhost:4000/v1/models | head -c 300 && echo ""

echo ""
echo "=== 2. Knowledge Ingest (Mandant: acme, Rolle: finance) ==="
curl -sf -X POST http://localhost:8001/ingest \
  -H "Content-Type: application/json" \
  -H "X-Tenant-ID: acme" \
  -d '{
    "title": "Reisekostenrichtlinie 2026",
    "content": "Spitzenwerte für Hotelkosten in Stuttgart betragen maximal 180 EUR pro Nacht. Belege müssen digital eingereicht werden.",
    "allowed_roles": ["finance"]
  }' && echo ""

echo ""
echo "=== 3. MCP Tool Call (knowledge_search) ==="
curl -sf -X POST http://localhost:8002/mcp \
  -H "Content-Type: application/json" \
  -H "X-Tenant-ID: acme" \
  -H "X-User-Roles: finance" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/call",
    "params": {
      "name": "knowledge_search",
      "arguments": {"query": "Hotelkosten Stuttgart", "limit": 3}
    }
  }' && echo ""

if [[ "$MODE" == "enterprise" ]]; then
  echo ""
  echo "=== 4. Enterprise PII-Guard Test ==="
  curl -sf -X POST http://localhost:8003/redact \
    -H "Content-Type: application/json" \
    -d '{"text": "Bitte überweisen an DE89370400440532013000 oder melden bei max@firma.de"}' && echo ""

  echo ""
  echo "=== 5. Enterprise Policy-Gate Test (Blockiert ohne Freigabe-Token) ==="
  curl -sf -X POST http://localhost:8002/mcp \
    -H "Content-Type: application/json" \
    -H "X-Tenant-ID: acme" \
    -d '{
      "jsonrpc": "2.0",
      "id": 2,
      "method": "tools/call",
      "params": {
        "name": "erp_create_booking",
        "arguments": {"reference": "INV-2026-01", "amount_eur": 1250.0}
      }
    }' && echo ""
fi

echo ""
echo "=== 6. Hash-verkettetes Audit-Log verifizieren ==="
curl -sf http://localhost:8002/audit/verify && echo ""

