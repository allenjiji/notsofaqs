from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .api.routers import ingest, qdrant_auth, query
from .core.config import settings


def create_app() -> FastAPI:
    app = FastAPI(title="NotSoFAQs AI", version="0.1.0")

    # Only origins named in ALLOWED_ORIGINS may call this service from a
    # browser, and the list is normally empty because requests arrive from the
    # Rails gateway rather than from page JavaScript.
    #
    # The previous configuration paired allow_origins=["*"] with
    # allow_credentials=True, which browsers reject outright and which would
    # otherwise let any website on the internet issue credentialed requests.
    origins = settings.allowed_origins
    if origins:
        app.add_middleware(
            CORSMiddleware,
            allow_origins=origins,
            allow_credentials=True,
            allow_methods=["GET", "POST"],
            allow_headers=["Content-Type", "X-Internal-Api-Key", "X-API-Key"],
        )

    app.include_router(ingest.router, prefix="")
    app.include_router(query.router, prefix="")
    app.include_router(qdrant_auth.router, prefix="/admin")
    return app
