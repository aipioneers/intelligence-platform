# Intelligence Platform (OI/EI)

Modulare KI-Plattform in zwei Editionen: **Open Intelligence (OI)** als transparente, 100 % Open-Source-basierte Referenzplattform und **Enterprise Intelligence (EI)** mit Supply-Chain-Hardening, SSO/RBAC, PII-Guardrails, kuratierten Business-Konnektoren, Revisionssicherheit und SLA-Betrieb. Die Edition wird über Docker-Compose-Profile gesteuert — eine einzige `docker-compose.yml` für beide.

Sechs Kernmodule: **Gateway** (LiteLLM, MIT-clean), **Workforce** (Paperclip), **Chat** (LibreChat), **Knowledge** (FastAPI + Qdrant/pgvector), **Connect** (MCP-Hub), **Engine** (Ollama/vLLM/SGLang) — plus Enterprise-Querschnitt **EI Guard** (PII), **EI Identity** (Keycloak) und **EI Observe** (Prometheus/Grafana).

## Schnellstart

```bash
chmod +x start.sh verify_stack.sh

# 1) Open Intelligence (Open-Core Basis) starten:
./start.sh open
./verify_stack.sh open

# 2) Auf Enterprise Intelligence umschalten (inkl. SSO, PII-Guard, RBAC, Policy-Gate & Grafana):
./start.sh enterprise
./verify_stack.sh enterprise

# 3) Alles sauber herunterfahren:
./start.sh down
```

Optional mit NVIDIA-GPU-Inferenz (vLLM): `./start.sh open --gpu`.

Konfiguration über `.env` (aus `.env.example` kopiert; `start.sh` macht das automatisch). Cloud-LLM-Keys leer lassen = 100 % lokaler Betrieb mit Ollama.

**Lokale Port-Mappings (Abweichung von der Produktspec):** Auf Maschinen mit laufenden lokalen Diensten sind drei Host-Ports verschoben — die interne Container-Topologie bleibt unverändert: Postgres `5432→15432`, Ollama `11434→11435`, Workforce `3100→3103`. Auf freien Maschinen können die Mappings in `docker-compose.yml` zurückgesetzt werden.

## Endpunkte

| Dienst | Port | Edition |
|--------|------|---------|
| Gateway (LiteLLM) | http://localhost:4000 | OI + EI |
| Workforce (Paperclip) | http://localhost:3103 | OI + EI |
| Chat (LibreChat) | http://localhost:3080 | OI + EI |
| Knowledge API (Swagger) | http://localhost:8001/docs | OI + EI |
| Connect MCP-Hub | http://localhost:8002/docs | OI + EI |
| Engine (Ollama) | http://localhost:11434 | OI + EI |
| EI Guard (PII Proxy) | http://localhost:8003/docs | nur EI |
| EI Identity (Keycloak) | http://localhost:8080 (admin / admin_change_me) | nur EI |
| EI Observe (Prometheus) | http://localhost:9090 | nur EI |
| EI Observe (Grafana) | http://localhost:3001 (admin / admin_change_me) | nur EI |

Nach dem Start `./verify_stack.sh <edition>` ausführen — sie testet Health-Checks, Knowledge-Ingest, MCP-Tool-Calls und (in EI) PII-Guard, Policy-Gate sowie die Hash-verkettete Audit-Kette Ende-zu-Ende.

**Workforce-Erststart:** Die Workforce läuft im offiziellen `authenticated/private`-Modus (Login-Pflicht, LAN-Zugriff). Beim allerersten Start http://localhost:3103 im Browser öffnen und das Setup abschließen (Instanz-Claim/Benutzeranlage). Der Zustand liegt persistent im Docker-Volume `paperclip_data` (`/paperclip`).

Produktspec: `content/docs/product-specs/intelligence-platform.md` im aipioneers-Monorepo.
