# Intelligence Platform (OI/EI)

Modulare KI-Plattform in zwei Editionen: **Pioneers: Open Intelligence (OI)** als transparente, 100 % Open-Source-basierte Referenzplattform und **Pioneers: Enterprise Intelligence (EI)** mit Supply-Chain-Hardening, SSO/RBAC, PII-Guardrails, kuratierten Business-Konnektoren, Revisionssicherheit und SLA-Betrieb. Die Edition wird über Docker-Compose-Profile gesteuert — eine einzige `docker-compose.yml` für beide.

Sechs Kernmodule: **Gateway** (LiteLLM, MIT-clean), **Workforce** (Paperclip), **Chat** (LibreChat), **Knowledge** (FastAPI + Qdrant/pgvector), **Connect** (MCP-Hub), **Engine** (Ollama/vLLM/SGLang) — plus Enterprise-Querschnitt **EI Guard** (PII), **EI Identity** (Keycloak) und **EI Observe** (Prometheus/Grafana).

## Schnellstart

```bash
chmod +x start.sh verify_stack.sh

# 1) Pioneers: Open Intelligence (Open-Core Basis) starten:
./start.sh open
./verify_stack.sh open

# 2) Auf Pioneers: Enterprise Intelligence umschalten (inkl. SSO, PII-Guard, RBAC, Policy-Gate & Grafana):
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
| Pioneers: Open Intelligence Gateway | http://localhost:4000 | OI + EI |
| Pioneers: Open Intelligence Workforce | http://localhost:3103 | OI + EI |
| Pioneers: Open Intelligence Chat | http://localhost:3080 | OI + EI |
| Pioneers: Open Intelligence Knowledge | http://localhost:8001/docs | OI + EI |
| Pioneers: Open Intelligence Connect | http://localhost:8002/docs | OI + EI |
| Pioneers: Open Intelligence Engine | http://localhost:11435 | OI + EI |
| Pioneers: Enterprise Intelligence Guard (PII Proxy) | http://localhost:8003/docs | nur EI |
| Pioneers: Enterprise Intelligence Identity (Keycloak) | http://localhost:8080 (admin / admin_change_me) | nur EI |
| Pioneers: Enterprise Intelligence Observe (Prometheus) | http://localhost:9090 | nur EI |
| Pioneers: Enterprise Intelligence Observe (Grafana) | http://localhost:3001 (admin / admin_change_me) | nur EI |

## Branding

Alle kunden sichtbaren Oberflächen tragen das Branding nach dem AI-Pioneers-Brand-Book (Weiß, `#1D1D1F`, Akzent `#0071E3`, System-Sans). Namensgebung (Nutzerentscheidung 2026-12-01): Editionen heißen **Pioneers: Open Intelligence** bzw. **Pioneers: Enterprise Intelligence**; Module tragen die Vollform als Präfix („Pioneers: Open Intelligence Workforce" usw.). Kurzform im Fließtext nach der ersten Nennung erlaubt.

- **Brand-Kit:** `brand/` — Wortmarken-SVGs (`wordmark-light.svg`, `wordmark-dark.svg`), Favicon-Sets (`brand/favicons/`), Theme-Tokens (`brand/theme.json`), Chat-Assets (`brand/chat/`).
- **Chat:** Assets per Single-File-Bind-Mounts über das gepinnte LibreChat-Image `v0.8.7` gelegt; Theme-Farben via `REACT_APP_THEME_*`-Env (RGB-Tripletts aus `theme.json`).
- **Workforce:** White-Label-Overlay `brand/overlay.sh` — kuratierte Einträge für die Kern-Sichtflächen (Titel, Login-Lockup, Erststart-, Einladungs- und Fehlerseiten, Webmanifest, Favicons, Vendor-Links → dieses Repo) plus globaler Prose-Pass, der das Standalone-Wort „Paperclip“ in allen UI-Quellen ersetzt. Ausgenommen (funktionale Referenzen): Code-Identifikatoren, Header (`X-Paperclip-*`), Protokoll-Marker, Vendor-/Subsystem-Namen („Paperclip Cloud“, „Paperclip Runner“, „Paperclip Sandbox“). Bei Paperclip-Upstream-Updates das Overlay neu prüfen — es bricht bei Drift sichtbar im Build.
- **Knowledge & Connect:** brandierte Landing-Pages auf `/` (im Code inline, keine externen Ressourcen).

## Limitationen

- **Gateway-Admin-UI:** LiteLLM 1.81 bietet keine Branding-API — `/ui` und die Swagger-Seite auf `/` bleiben LiteLLM-Standard. Die API selbst und die Modell-Aliase sind kundenneutral.
- **Workforce-Residuen:** Das Overlay ersetzt „Paperclip“ in UI-Texten konservativ (nur String-Literale und reine JSX-Textknoten; Code-Positionen bleiben unangetastet). Verbleiben deshalb: Vendor-/Subsystem-Namen („Paperclip Cloud“/„Runner“/„Sandbox“/„Notebook“/„Labs“ — reale Upstream-Komponenten), Protokoll-Marker (`[Paperclip application notification]`, `X-Paperclip-*`-Header), MCP-Tool-Namen/-Beschreibungen (`paperclipMe`, `paperclipApiRequest` — Protokoll-Identifikatoren), Code-Identifikatoren sowie vereinzelt Prose in tiefen Admin-Flows (Secrets, SSH-Keys, Org-Anbindung) und auf der Agent-Detail-Seite (Parser-Edge-Cases). Upstream-Doku: https://docs.paperclip.ing.
- **Engine:** Ollama hat kein UI.

Nach dem Start `./verify_stack.sh <edition>` ausführen — sie testet Health-Checks, Knowledge-Ingest, MCP-Tool-Calls und (in EI) PII-Guard, Policy-Gate sowie die Hash-verkettete Audit-Kette Ende-zu-Ende.

**Workforce-Erststart:** Die Workforce läuft im offiziellen `authenticated/private`-Modus (Login-Pflicht, LAN-Zugriff). Beim allerersten Start http://localhost:3103 im Browser öffnen und das Setup abschließen (Instanz-Claim/Benutzeranlage). Der Zustand liegt persistent im Docker-Volume `paperclip_data` (`/paperclip`).

Produktspec: `content/docs/product-specs/intelligence-platform.md` im aipioneers-Monorepo.
