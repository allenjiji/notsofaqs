import httpx

from .app import create_app
from .core.config import Settings

settings = Settings()

app = create_app()

@app.get("/health")
def health():
    ok_qdrant = False
    try:
        r = httpx.get(f"{settings.QDRANT_URL}/healthz", timeout=2.0)
        ok_qdrant = r.status_code == 200
    except Exception:
        ok_qdrant = False
    return { "status": "ok" if ok_qdrant else "degraded", "qdrant": ok_qdrant }
