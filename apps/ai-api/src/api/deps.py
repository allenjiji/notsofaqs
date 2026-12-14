"""Request authentication for the AI service.

This service holds the OpenAI key and every tenant's vector collection, and its
endpoints take `tenant_id` as a plain request field. Without authentication,
anyone who can reach it can read or poison any tenant's knowledge base by
naming that tenant. It is therefore never exposed publicly: the Rails gateway
calls it with a shared secret.
"""

import hmac
from typing import Optional

from fastapi import Header, HTTPException, status

from ..core.config import settings


def _check(provided: Optional[str], expected: Optional[str], label: str) -> dict:
    if not expected:
        # Fail closed. A missing secret is a deployment error, not permission
        # to skip the check.
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=f"{label} is not configured",
        )

    if not provided:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="API key required",
        )

    # Constant-time comparison: a plain `!=` leaks the key a character at a
    # time to anyone who can measure response latency.
    if not hmac.compare_digest(provided, expected):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Invalid API key",
        )

    return {"authenticated": True}


def require_internal_key(x_internal_api_key: Optional[str] = Header(None)) -> dict:
    """Guards the service-to-service endpoints (/ingest, /query)."""
    return _check(x_internal_api_key, settings.INTERNAL_API_KEY, "INTERNAL_API_KEY")


def require_admin_key(x_api_key: Optional[str] = Header(None)) -> dict:
    """Guards the operational /admin endpoints."""
    return _check(x_api_key, settings.ADMIN_API_KEY, "ADMIN_API_KEY")
