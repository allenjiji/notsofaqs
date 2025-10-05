from qdrant_client import QdrantClient
from qdrant_client.models import VectorParams, Distance


def qdrant_client() -> QdrantClient:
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
