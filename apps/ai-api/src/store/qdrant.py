import os
from qdrant_client import QdrantClient
from qdrant_client.models import VectorParams, Distance


def qdrant_client() -> QdrantClient:
    # Check if we have a custom Qdrant URL (for Railway deployment)
    qdrant_url = os.getenv("QDRANT_URL")
    if qdrant_url:
        return QdrantClient(url=qdrant_url)
    else:
        # Fallback to local Docker setup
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
