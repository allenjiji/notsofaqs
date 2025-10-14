from fastapi import APIRouter, HTTPException, Depends, Header
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import os
from typing import Optional
from ...core.config import settings

router = APIRouter()
security = HTTPBearer()

# Admin API Key for Qdrant access
ADMIN_API_KEY = settings.ADMIN_API_KEY

def verify_admin_api_key(x_api_key: str = Header(None)):
    """Verify admin API key for Qdrant access"""
    if not ADMIN_API_KEY:
        raise HTTPException(status_code=500, detail="Admin API key not configured")

    if not x_api_key:
        raise HTTPException(status_code=401, detail="API key required")

    if x_api_key != ADMIN_API_KEY:
        raise HTTPException(status_code=403, detail="Invalid API key")

    return {"authenticated": True}

@router.get("/qdrant-auth")
async def get_qdrant_access_token(auth: dict = Depends(verify_admin_api_key)):
    """Generate a Qdrant access token for authenticated admin users"""

    qdrant_api_key = settings.QDRANT_API_KEY

    if not qdrant_api_key:
        raise HTTPException(status_code=500, detail="Qdrant API key not configured")

    return {
        "access_token": qdrant_api_key,
        "qdrant_url": settings.QDRANT_URL,
        "message": "Qdrant access token generated successfully"
    }

@router.get("/qdrant-status")
async def get_qdrant_status(auth: dict = Depends(verify_admin_api_key)):
    """Get Qdrant service status for admin users"""
    try:
        import httpx

        qdrant_url = settings.QDRANT_URL
        qdrant_api_key = settings.QDRANT_API_KEY

        async with httpx.AsyncClient() as client:
            headers = {}
            if qdrant_api_key:
                headers["api-key"] = qdrant_api_key

            response = await client.get(f"{qdrant_url}/collections", headers=headers)

            if response.status_code == 200:
                collections = response.json()
                return {
                    "status": "healthy",
                    "collections": collections.get("result", {}).get("collections", []),
                    "total_collections": len(collections.get("result", {}).get("collections", []))
                }
            else:
                return {
                    "status": "error",
                    "error": f"Qdrant returned status {response.status_code}"
                }

    except Exception as e:
        return {
            "status": "error",
            "error": str(e)
        }
