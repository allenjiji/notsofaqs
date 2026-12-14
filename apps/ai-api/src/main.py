import logging

import httpx

from .app import create_app
from .core.config import settings

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(name)s %(message)s",
)

app = create_app()


@app.get("/health")
def health() -> dict:
    """Liveness and vector-store reachability.

    Public and deliberately uninformative: it reports whether dependencies are
    reachable without naming versions, hosts or collections.
    """
    qdrant_ok = False
    try:
        response = httpx.get(f"{settings.QDRANT_URL}/healthz", timeout=2.0)
        qdrant_ok = response.status_code == 200
    except httpx.HTTPError:
        qdrant_ok = False

    return {"status": "ok" if qdrant_ok else "degraded", "qdrant": qdrant_ok}
