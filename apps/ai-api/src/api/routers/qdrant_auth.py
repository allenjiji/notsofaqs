"""Operational endpoints for inspecting the vector store.

The previous `/qdrant-auth` endpoint returned the raw Qdrant API key to its
caller so a browser could talk to Qdrant directly. That turns one admin session
into permanent, unscoped database credentials that cannot be revoked without
rotating the key for every service. It has been removed: the status endpoint
below reports what an operator actually needs, and the key stays server-side.
"""

import logging

import httpx
from fastapi import APIRouter, Depends

from ...core.config import settings
from ..deps import require_admin_key

logger = logging.getLogger(__name__)

router = APIRouter()


@router.get("/qdrant-status")
async def qdrant_status(_auth: dict = Depends(require_admin_key)) -> dict:
    """Report vector store reachability and per-collection point counts."""
    headers = {}
    if settings.QDRANT_API_KEY:
        headers["api-key"] = settings.QDRANT_API_KEY

    try:
        async with httpx.AsyncClient(timeout=settings.HTTP_TIMEOUT_SECONDS) as client:
            response = await client.get(
                f"{settings.QDRANT_URL}/collections", headers=headers
            )

        if response.status_code != 200:
            logger.error("Qdrant /collections returned HTTP %s", response.status_code)
            return {"status": "error", "error": "vector store returned an error"}

        collections = response.json().get("result", {}).get("collections", [])
        return {
            "status": "healthy",
            "collections": [c.get("name") for c in collections],
            "total_collections": len(collections),
        }
    except httpx.HTTPError as exc:
        logger.error("Qdrant status check failed: %s", type(exc).__name__)
        return {"status": "error", "error": "vector store is unreachable"}
