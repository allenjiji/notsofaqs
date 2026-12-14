"""Similarity search over a tenant's Qdrant collection."""

import logging
from typing import List

from langchain.schema import Document
from langchain_community.vectorstores import Qdrant as LCQdrant

from ..core.config import settings
from ..store.qdrant import collection_name_for, qdrant_client
from .embeddings import embeddings

logger = logging.getLogger(__name__)


class CollectionMissingError(Exception):
    """The tenant has no collection yet, i.e. nothing has been indexed."""


def retrieve_docs(tenant_id: str, question: str, k: int | None = None) -> List[Document]:
    """Return the k most similar chunks for `question` within `tenant_id`.

    Each returned document carries its similarity score in metadata so callers
    can reason about how strong the match was.
    """
    k = k or settings.RETRIEVAL_TOP_K
    collection = collection_name_for(tenant_id)
    client = qdrant_client()

    if not client.collection_exists(collection):
        raise CollectionMissingError(collection)

    store = LCQdrant(
        client=client,
        collection_name=collection,
        embeddings=embeddings(),
    )

    # The scored variant is used rather than a bare retriever so the score
    # survives into metadata instead of being discarded.
    results = store.similarity_search_with_score(question, k=k)

    docs: List[Document] = []
    for doc, score in results:
        doc.metadata = {**doc.metadata, "score": float(score)}
        docs.append(doc)

    return docs
