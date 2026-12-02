import hashlib
import os
import uuid
from typing import List, Optional

from fastapi import FastAPI, Header, HTTPException
from fastapi.responses import HTMLResponse
from pydantic import BaseModel, Field
from qdrant_client import QdrantClient
from qdrant_client.http import models as qmodels

EDITION = os.getenv("EDITION", "open").lower()
BRAND = "Pioneers: Enterprise Intelligence" if EDITION == "enterprise" else "Pioneers: Open Intelligence"
QDRANT_URL = os.getenv("QDRANT_URL", "http://qdrant:6333")
COLLECTION_NAME = os.getenv("KNOWLEDGE_COLLECTION", "intelligence_docs")
VECTOR_DIM = 64  # Leichtgewichtiger deterministischer Embedding-Fallback für lokalen Start

app = FastAPI(
    title=f"{BRAND} Knowledge",
    description="Dokumenten-Ingest, Chunking & Vektorsuche — Teil der Pioneers-Plattform.",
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
        f"{BRAND} Knowledge",
        "Dokumenten-Ingest, Chunking & Vektorsuche.",
    )


qdrant = QdrantClient(url=QDRANT_URL)


def ensure_collection() -> None:
    collections = [c.name for c in qdrant.get_collections().collections]
    if COLLECTION_NAME not in collections:
        qdrant.create_collection(
            collection_name=COLLECTION_NAME,
            vectors_config=qmodels.VectorParams(
                size=VECTOR_DIM, distance=qmodels.Distance.COSINE
            ),
        )


def deterministic_embed(text: str) -> List[float]:
    """
    Lokal sofort lauffähiges Hash-Embedding (Null-Abhängigkeit).
    Für Produktion einfach durch einen Aufruf an http://gateway:4000/v1/embeddings ersetzen.
    """
    vec = [0.0] * VECTOR_DIM
    tokens = text.lower().split()
    if not tokens:
        return vec
    for tok in tokens:
        digest = hashlib.sha256(tok.encode("utf-8")).digest()
        for i in range(VECTOR_DIM):
            vec[i] += (digest[i % len(digest)] / 255.0) - 0.5
    norm = sum(v * v for v in vec) ** 0.5 or 1.0
    return [v / norm for v in vec]


def chunk_text(text: str, chunk_size: int = 500, overlap: int = 80) -> List[str]:
    words = text.split()
    if not words:
        return []
    chunks, start = [], 0
    while start < len(words):
        end = start + chunk_size
        chunks.append(" ".join(words[start:end]))
        start += max(1, chunk_size - overlap)
    return chunks


class IngestRequest(BaseModel):
    doc_id: Optional[str] = None
    title: str
    content: str
    tenant_id: str = "default"
    allowed_roles: List[str] = Field(default_factory=lambda: ["public"])


class SearchRequest(BaseModel):
    query: str
    limit: int = 5
    tenant_id: str = "default"


@app.on_event("startup")
def startup_event() -> None:
    ensure_collection()


@app.get("/health")
def health() -> dict:
    return {"status": "ok", "service": "knowledge", "edition": EDITION}


@app.post("/ingest")
def ingest_document(
    req: IngestRequest,
    x_tenant_id: Optional[str] = Header(default=None),
) -> dict:
    ensure_collection()
    tenant = x_tenant_id or req.tenant_id
    doc_id = req.doc_id or str(uuid.uuid4())
    chunks = chunk_text(req.content)
    if not chunks:
        raise HTTPException(status_code=400, detail="Leerer Dokumentinhalt.")

    points = []
    for idx, chunk in enumerate(chunks):
        points.append(
            qmodels.PointStruct(
                id=str(uuid.uuid4()),
                vector=deterministic_embed(chunk),
                payload={
                    "doc_id": doc_id,
                    "title": req.title,
                    "chunk_index": idx,
                    "text": chunk,
                    "tenant_id": tenant,
                    "allowed_roles": req.allowed_roles,
                },
            )
        )

    qdrant.upsert(collection_name=COLLECTION_NAME, points=points)
    return {
        "status": "ingested",
        "doc_id": doc_id,
        "tenant_id": tenant,
        "chunks_stored": len(points),
    }


@app.post("/search")
def search_documents(
    req: SearchRequest,
    x_tenant_id: Optional[str] = Header(default=None),
    x_user_roles: Optional[str] = Header(default="public"),
) -> dict:
    ensure_collection()
    tenant = x_tenant_id or req.tenant_id
    roles = [r.strip() for r in (x_user_roles or "public").split(",") if r.strip()]

    must_conditions = [
        qmodels.FieldCondition(
            key="tenant_id", match=qmodels.MatchValue(value=tenant)
        )
    ]

    # Enterprise Intelligence erzwingt Document-Level-RBAC
    if EDITION == "enterprise" and "ei-admin" not in roles:
        must_conditions.append(
            qmodels.FieldCondition(
                key="allowed_roles", match=qmodels.MatchAny(any=roles)
            )
        )

    hits = qdrant.search(
        collection_name=COLLECTION_NAME,
        query_vector=deterministic_embed(req.query),
        query_filter=qmodels.Filter(must=must_conditions),
        limit=req.limit,
    )

    return {
        "edition": EDITION,
        "tenant_id": tenant,
        "applied_roles": roles,
        "results": [
            {
                "score": round(hit.score, 4),
                "doc_id": hit.payload.get("doc_id"),
                "title": hit.payload.get("title"),
                "text": hit.payload.get("text"),
                "allowed_roles": hit.payload.get("allowed_roles"),
            }
            for hit in hits
        ],
    }

