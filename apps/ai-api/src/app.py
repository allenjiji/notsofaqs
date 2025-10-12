from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .api.routers import ingest, query, qdrant_auth

def create_app() -> FastAPI:
    app = FastAPI(title="NotSoFAQ AI", version="0.1.0")
    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"], allow_credentials=True,
        allow_methods=["*"], allow_headers=["*"],
    )
    app.include_router(ingest.router, prefix="")
    app.include_router(query.router,  prefix="")
    app.include_router(qdrant_auth.router, prefix="/admin")
    return app
