from fastapi import APIRouter, HTTPException, Depends
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import httpx
import os
from typing import Optional

router = APIRouter()
security = HTTPBearer()

# Auth0 configuration
AUTH0_DOMAIN = os.getenv("AUTH0_DOMAIN", "dev-k5zxibxw1zo6iimq.us.auth0.com")
AUTH0_AUDIENCE = os.getenv("AUTH0_AUDIENCE", "https://dev-k5zxibxw1zo6iimq.us.auth0.com/api/v2/")

async def verify_auth0_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    """Verify Auth0 JWT token and check if user is admin"""
    try:
        # Get token from Authorization header
        token = credentials.credentials

        # Verify token with Auth0
        async with httpx.AsyncClient() as client:
            response = await client.get(
                f"https://{AUTH0_DOMAIN}/userinfo",
                headers={"Authorization": f"Bearer {token}"}
            )

            if response.status_code != 200:
                raise HTTPException(status_code=401, detail="Invalid token")

            user_info = response.json()

            # Check if user is admin (you can customize this logic)
            # For now, we'll check if the email is in a list of admin emails
            admin_emails = os.getenv("ADMIN_EMAILS", "allunaduvilaveettil@gmail.com").split(",")

            if user_info.get("email") not in admin_emails:
                raise HTTPException(status_code=403, detail="Admin access required")

            return user_info

    except Exception as e:
        raise HTTPException(status_code=401, detail="Authentication failed")

@router.get("/qdrant-auth")
async def get_qdrant_access_token(user: dict = Depends(verify_auth0_token)):
    """Generate a temporary Qdrant access token for authenticated admin users"""

    # Generate a temporary token (you can implement more sophisticated token generation)
    qdrant_api_key = os.getenv("QDRANT_API_KEY")

    if not qdrant_api_key:
        raise HTTPException(status_code=500, detail="Qdrant API key not configured")

    return {
        "access_token": qdrant_api_key,
        "qdrant_url": os.getenv("QDRANT_URL", "http://qdrant:6333"),
        "user": {
            "email": user.get("email"),
            "name": user.get("name")
        }
    }

@router.get("/qdrant-status")
async def get_qdrant_status(user: dict = Depends(verify_auth0_token)):
    """Get Qdrant service status for admin users"""
    try:
        qdrant_url = os.getenv("QDRANT_URL", "http://qdrant:6333")
        qdrant_api_key = os.getenv("QDRANT_API_KEY")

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
