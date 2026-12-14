"""Qdrant client and per-tenant collection helpers."""

import re

from qdrant_client import QdrantClient
from qdrant_client.models import Distance, VectorParams

from ..core.config import settings

# Tenant slugs come from the request body, and the slug becomes part of a
# collection name. Restrict it to characters that cannot be used to address a
# different collection.
_SAFE_TENANT_ID = re.compile(r"[a-z0-9][a-z0-9_-]{0,62}")


class InvalidTenantError(ValueError):
    """The tenant identifier is not a usable collection name component."""


def collection_name_for(tenant_id: str) -> str:
    slug = (tenant_id or "").strip().lower()
    # fullmatch, not match: match() would accept a prefix and silently
    # truncate anything appended to a valid slug.
    if not _SAFE_TENANT_ID.fullmatch(slug):
        raise InvalidTenantError("tenant_id must be lowercase alphanumeric with - or _")
    return f"{settings.COLLECTION_PREFIX}{slug}"


def qdrant_client() -> QdrantClient:
    return QdrantClient(
        url=settings.QDRANT_URL,
        api_key=settings.QDRANT_API_KEY or None,
        timeout=int(settings.HTTP_TIMEOUT_SECONDS),
    )


def ensure_collection(client: QdrantClient, collection_name: str, embedding_fn) -> None:
    """Create the collection if it does not exist.

    The vector size is probed from the embedding model rather than hard-coded,
    so changing EMBEDDING_MODEL does not silently create a mismatched
    collection.
    """
    if client.collection_exists(collection_name):
        return

    dim = len(embedding_fn.embed_query("dimension probe"))
    client.create_collection(
        collection_name=collection_name,
        vectors_config=VectorParams(size=dim, distance=Distance.COSINE),
    )
