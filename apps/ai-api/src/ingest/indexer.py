from typing import List

from langchain.schema import Document
from langchain_community.vectorstores import Qdrant as LCQdrant

from ..rag.embeddings import embeddings
from ..store.qdrant import collection_name_for, ensure_collection, qdrant_client


def upsert_docs(tenant_id: str, docs: List[Document]) -> int:
    """Embed and store `docs` in the tenant's collection, returning the count."""
    if not docs:
        return 0

    collection = collection_name_for(tenant_id)
    client = qdrant_client()
    embedding_fn = embeddings()

    ensure_collection(client, collection, embedding_fn)

    store = LCQdrant(
        client=client,
        collection_name=collection,
        embeddings=embedding_fn,
    )
    store.add_documents(docs)
    return len(docs)
