from langchain_openai import OpenAIEmbeddings

from ..core.config import settings


def embeddings() -> OpenAIEmbeddings:
    """Embedding model used for both indexing and querying.

    Indexing and querying MUST use the same model: vectors from two different
    models are not comparable, and mixing them silently degrades retrieval
    rather than raising an error.
    """
    return OpenAIEmbeddings(
        model=settings.EMBEDDING_MODEL,
        api_key=settings.OPENAI_API_KEY,
        timeout=settings.HTTP_TIMEOUT_SECONDS,
    )
