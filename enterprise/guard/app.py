import re
from typing import List

from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="Pioneers: Enterprise Intelligence Guard (PII & Policy)", version="1.0.0")

PATTERNS = [
    ("IBAN", re.compile(r"\b[A-Z]{2}\d{2}[A-Z0-9]{11,30}\b")),
    ("EMAIL", re.compile(r"\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b")),
    ("PHONE", re.compile(r"(?:\+49|0049|0)[1-9]\d{1,4}[\s/-]?\d{3,10}")),
    ("DE_TAX_ID", re.compile(r"\b\d{11}\b")),
]


class GuardRequest(BaseModel):
    text: str


@app.get("/health")
def health() -> dict:
    return {"status": "ok", "service": "ei-guard"}


@app.post("/redact")
def redact_pii(req: GuardRequest) -> dict:
    redacted = req.text
    findings: List[str] = []
    for label, pattern in PATTERNS:
        if pattern.search(redacted):
            findings.append(label)
            redacted = pattern.sub(f"[REDACTED_{label}]", redacted)
    return {
        "redacted_text": redacted,
        "pii_detected": bool(findings),
        "categories": findings,
    }

