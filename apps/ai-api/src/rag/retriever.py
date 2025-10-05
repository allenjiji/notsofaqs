from langchain_community.vectorstores import Qdrant as LCQdrant
from langchain.schema import Document
from typing import List
from ..store.qdrant import qdrant_client
from ..rag.embeddings import embeddings
from ..core.config import settings

def retrieve_docs(tenant_id: str, question: str, k: int = 4) -> List[Document]:
    collection = f"{settings.COLLECTION_PREFIX}{tenant_id}"
    vs = LCQdrant(
        client=qdrant_client(),
        collection_name=collection,
        embeddings=embeddings(),
    )
    return vs.as_retriever(search_kwargs={"k": k}).get_relevant_documents(question)
