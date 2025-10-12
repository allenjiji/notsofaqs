import os
from qdrant_client import QdrantClient
from qdrant_client.models import VectorParams, Distance


def qdrant_client() -> QdrantClient:
    # Check if we have a custom Qdrant URL (for Railway deployment)
    qdrant_url = os.getenv("QDRANT_URL")
    qdrant_api_key = os.getenv("QDRANT_API_KEY")

    if qdrant_url:
        # Use API key if provided
        if qdrant_api_key:
            return QdrantClient(url=qdrant_url, api_key=qdrant_api_key)
        else:
            return QdrantClient(url=qdrant_url)
    else:
        # Fallback to local Docker setup
        if qdrant_api_key:
            return QdrantClient(host="qdrant", port=6333, api_key=qdrant_api_key)
        else:
            return QdrantClient(host="qdrant", port=6333)


def ensure_collection(client, collection_name, embedding_fn):
    dim = len(embedding_fn.embed_query("dimension_probe"))
    existing = None
    try:
        existing = client.get_collection(collection_name)
    except Exception:
        pass
    if not existing:
        client.create_collection(
            collection_name=collection_name,
            vectors_config=VectorParams(size=dim, distance=Distance.COSINE),
        )
