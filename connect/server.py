import hashlib
import json
import os
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, Optional

import httpx
from fastapi import FastAPI, Header, HTTPException
from fastapi.responses import HTMLResponse
from pydantic import BaseModel

EDITION = os.getenv("EDITION", "open").lower()
BRAND = "Pioneers: Enterprise Intelligence" if EDITION == "enterprise" else "Pioneers: Open Intelligence"
KNOWLEDGE_URL = os.getenv("KNOWLEDGE_URL", "http://knowledge:8001")
GUARD_URL = os.getenv("GUARD_URL", "http://ei-guard:8003")
AUDIT_FILE = Path("/data/audit/mcp_audit_chain.jsonl")

app = FastAPI(
    title=f"{BRAND} Connect (MCP Hub)",
    description="MCP-Hub mit Standard-Tools — Teil der Pioneers-Plattform.",
    version="1.0.0",
)

_WM_TEXT = BRAND
_WM_W = 520 if EDITION == "enterprise" else 420
_WORDMARK_SVG = (
    f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {_WM_W} 40" role="img" aria-label="{_WM_TEXT}" style="height:28px;width:auto">'
    f'<text x="0" y="29" font-family="-apple-system, BlinkMacSystemFont, \'Helvetica Neue\', Arial, sans-serif" '
    f'font-size="28" font-weight="600" letter-spacing="-0.56" fill="#1D1D1F">{_WM_TEXT}</text></svg>'
)


def _landing_page(name: str, subline: str) -> str:
    """Statische brandierte Startseite (Brand-Book: Weiß, #1D1D1F, Akzent #0071E3, System-Sans)."""
    return f"""<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1"/>
<title>{name}</title>
<style>
  body {{ margin:0; background:#FFFFFF; color:#1D1D1F;
         font-family:-apple-system, BlinkMacSystemFont, 'Helvetica Neue', 'Segoe UI', Arial, sans-serif; }}
  main {{ min-height:100vh; display:flex; flex-direction:column; align-items:center; justify-content:center; gap:16px; padding:2rem; }}
  h1 {{ font-size:1.5rem; font-weight:600; letter-spacing:-0.02em; margin:0.5rem 0 0; }}
  p {{ color:#6E6E73; margin:0; }}
  nav {{ margin-top:1.5rem; display:flex; gap:2rem; }}
  a {{ color:#0071E3; text-decoration:none; font-weight:500; }}
  a:hover {{ text-decoration:underline; }}
</style>
</head>
<body>
<main>
  {_WORDMARK_SVG}
  <h1>{name}</h1>
  <p>{subline}</p>
  <nav><a href="/docs">API-Dokumentation</a><a href="/health">Status</a></nav>
</main>
</body>
</html>"""


@app.get("/", response_class=HTMLResponse, include_in_schema=False)
def landing() -> str:
    return _landing_page(
        f"{BRAND} Connect",
        "MCP-Hub & kuratierte Tools.",
    )

# Werkzeuge, die in Enterprise Intelligence zwingend ein Freigabe-Token verlangen
APPROVAL_REQUIRED_TOOLS = {"erp_create_booking", "mail_send_external"}


def append_audit_event(entry: Dict[str, Any]) -> str:
    """Schreibt manipulationssichere, SHA-256-verkettete Audit-Logs."""
    AUDIT_FILE.parent.mkdir(parents=True, exist_ok=True)
    prev_hash = "GENESIS"
    if AUDIT_FILE.exists():
        lines = AUDIT_FILE.read_text(encoding="utf-8").strip().splitlines()
        if lines:
            prev_hash = json.loads(lines[-1]).get("hash", "GENESIS")

    payload = {
        "timestamp": datetime.now(timezone.utc).isoformat(),
        "edition": EDITION,
        "prev_hash": prev_hash,
        **entry,
    }
    raw = json.dumps(payload, sort_keys=True, ensure_ascii=False)
    digest = hashlib.sha256(raw.encode("utf-8")).hexdigest()
    payload["hash"] = digest

    with AUDIT_FILE.open("a", encoding="utf-8") as fh:
        fh.write(json.dumps(payload, ensure_ascii=False) + "\n")
    return digest


class MCPRequest(BaseModel):
    jsonrpc: str = "2.0"
    id: Any = 1
    method: str
    params: Dict[str, Any] = {}


TOOLS_CATALOG = [
    {
        "name": "knowledge_search",
        "description": "Durchsucht das Unternehmenswissen (OI/EI Knowledge) mandanten- und rollengeprüft.",
        "inputSchema": {
            "type": "object",
            "properties": {"query": {"type": "string"}, "limit": {"type": "integer"}},
            "required": ["query"],
        },
    },
    {
        "name": "erp_create_booking",
        "description": "Beispiel für eine schreibende Business-Aktion (Enterprise: Human-in-the-Loop Pflicht).",
        "inputSchema": {
            "type": "object",
            "properties": {"reference": {"type": "string"}, "amount_eur": {"type": "number"}},
            "required": ["reference", "amount_eur"],
        },
    },
]


@app.get("/health")
def health() -> dict:
    return {"status": "ok", "service": "connect-mcp", "edition": EDITION}


@app.get("/audit/verify")
def verify_audit_chain() -> dict:
    if not AUDIT_FILE.exists():
        return {"valid": True, "entries": 0}
    lines = AUDIT_FILE.read_text(encoding="utf-8").strip().splitlines()
    expected_prev = "GENESIS"
    for idx, line in enumerate(lines):
        record = json.loads(line)
        stored_hash = record.pop("hash", None)
        if record.get("prev_hash") != expected_prev:
            return {"valid": False, "broken_at": idx, "reason": "prev_hash mismatch"}
        recomputed = hashlib.sha256(
            json.dumps(record, sort_keys=True, ensure_ascii=False).encode("utf-8")
        ).hexdigest()
        if recomputed != stored_hash:
            return {"valid": False, "broken_at": idx, "reason": "hash tampered"}
        expected_prev = stored_hash
    return {"valid": True, "entries": len(lines), "head_hash": expected_prev}


@app.post("/mcp")
async def mcp_endpoint(
    req: MCPRequest,
    x_tenant_id: str = Header(default="default"),
    x_user_roles: str = Header(default="public"),
    x_approval_token: Optional[str] = Header(default=None),
) -> dict:
    if req.method == "tools/list":
        return {"jsonrpc": "2.0", "id": req.id, "result": {"tools": TOOLS_CATALOG}}

    if req.method != "tools/call":
        raise HTTPException(status_code=400, detail=f"Unbekannte MCP-Methode: {req.method}")

    tool_name = req.params.get("name")
    args = req.params.get("arguments", {})

    # Enterprise Policy-Gate: Freigabe-Pflicht für kritische Aktionen
    if EDITION == "enterprise" and tool_name in APPROVAL_REQUIRED_TOOLS:
        if not x_approval_token:
            audit_hash = append_audit_event(
                {
                    "tool": tool_name,
                    "tenant_id": x_tenant_id,
                    "roles": x_user_roles,
                    "decision": "BLOCKED_APPROVAL_REQUIRED",
                }
            )
            return {
                "jsonrpc": "2.0",
                "id": req.id,
                "error": {
                    "code": -32001,
                    "message": f"Enterprise Policy: '{tool_name}' erfordert X-Approval-Token (Human-in-the-Loop).",
                    "data": {"audit_hash": audit_hash},
                },
            }

    result_payload: Any
    async with httpx.AsyncClient(timeout=20.0) as client:
        if tool_name == "knowledge_search":
            query = str(args.get("query", ""))
            # In Enterprise Edition: PII-Maskierung über EI Guard
            if EDITION == "enterprise":
                try:
                    guard_resp = await client.post(
                        f"{GUARD_URL}/redact", json={"text": query}
                    )
                    if guard_resp.status_code == 200:
                        query = guard_resp.json().get("redacted_text", query)
                except httpx.HTTPError:
                    pass

            resp = await client.post(
                f"{KNOWLEDGE_URL}/search",
                headers={"X-Tenant-ID": x_tenant_id, "X-User-Roles": x_user_roles},
                json={"query": query, "limit": int(args.get("limit", 5))},
            )
            result_payload = resp.json()

        elif tool_name == "erp_create_booking":
            result_payload = {
                "status": "booked_simulated",
                "reference": args.get("reference"),
                "amount_eur": args.get("amount_eur"),
                "approved_by_token": bool(x_approval_token),
            }
        else:
            raise HTTPException(status_code=404, detail=f"Unbekanntes Tool: {tool_name}")

    audit_hash = append_audit_event(
        {
            "tool": tool_name,
            "tenant_id": x_tenant_id,
            "roles": x_user_roles,
            "decision": "EXECUTED",
        }
    )

    return {
        "jsonrpc": "2.0",
        "id": req.id,
        "result": {
            "content": [{"type": "json", "json": result_payload}],
            "audit_hash": audit_hash,
        },
    }

