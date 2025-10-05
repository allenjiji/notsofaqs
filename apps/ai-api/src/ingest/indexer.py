from langchain.schema import Document
from langchain_community.vectorstores import Qdrant as LCQdrant
from typing import List
from ..store.qdrant import qdrant_client, ensure_collection
from ..rag.embeddings import embeddings


def upsert_docs(tenant_id: str, docs: List[Document]) -> int:
    if not docs:
        return 0
    collection = f"notsofaq_{tenant_id}"
    ensure_collection(qdrant_client(), collection, embeddings())
    vs = LCQdrant(client=qdrant_client(), collection_name=collection, embeddings=embeddings())
    vs.add_documents(docs)
    return len(docs)
