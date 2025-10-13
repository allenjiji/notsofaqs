import httpx
from fastapi import HTTPException, Depends, Header
from typing import Optional

from .app import create_app
from .core.config import Settings

settings = Settings()

app = create_app()

# Admin API Key for protected endpoints
ADMIN_API_KEY = settings.ADMIN_API_KEY

def verify_admin_api_key(x_api_key: Optional[str] = Header(None)):
    """Verify admin API key for protected endpoints"""
    if not ADMIN_API_KEY:
        raise HTTPException(status_code=500, detail="Admin API key not configured")

    if not x_api_key:
        raise HTTPException(status_code=401, detail="API key required")

    if x_api_key != ADMIN_API_KEY:
        raise HTTPException(status_code=403, detail="Invalid API key")

    return {"authenticated": True}

@app.get("/")
def root(auth: dict = Depends(verify_admin_api_key)):
    """Root endpoint - requires admin authentication"""
    return {
        "message": "NotSoFAQs AI API",
        "version": "1.0.0",
        "status": "authenticated"
    }

@app.get("/health")
def health():
    """Health check endpoint - public access for monitoring"""
    ok_qdrant = False
    try:
        r = httpx.get(f"{settings.QDRANT_URL}/healthz", timeout=2.0)
        ok_qdrant = r.status_code == 200
    except Exception:
        ok_qdrant = False
    return { "status": "ok" if ok_qdrant else "degraded", "qdrant": ok_qdrant }
