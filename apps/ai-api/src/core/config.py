from typing import Optional

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Runtime configuration, read from the environment.

    Required values have no default on purpose: the service should refuse to
    boot with a missing credential rather than start up and fail per-request.
    """

    OPENAI_API_KEY: str
    QDRANT_URL: str = "http://qdrant:6333"
    QDRANT_API_KEY: str

    # Shared secret for service-to-service calls from the Rails gateway.
    # /ingest and /query refuse every request when this is unset, rather than
    # falling back to being open.
    INTERNAL_API_KEY: Optional[str] = None

    # Separate, higher-privilege secret for the /admin endpoints.
    ADMIN_API_KEY: Optional[str] = None

    COLLECTION_PREFIX: str = "tenant_"

    # Comma-separated list of browser origins allowed to call this service
    # directly. Normally empty: traffic arrives via the Rails gateway, not from
    # a browser.
    ALLOWED_ORIGINS: str = ""

    # --- Retrieval and generation ------------------------------------------
    EMBEDDING_MODEL: str = "text-embedding-3-small"
    CHAT_MODEL: str = "gpt-4o-mini"
    RETRIEVAL_TOP_K: int = 4
    CHUNK_SIZE: int = 800
    CHUNK_OVERLAP: int = 120

    # Characters of each retrieved chunk placed in the prompt. Bounds the
    # context window and therefore the per-question cost.
    CONTEXT_CHARS_PER_CHUNK: int = 1000
    CITATION_SNIPPET_CHARS: int = 240

    # --- Limits -------------------------------------------------------------
    MAX_QUESTION_CHARS: int = 2000
    MAX_DOCUMENT_BYTES: int = 10 * 1024 * 1024
    MAX_INGEST_ITEMS: int = 25
    HTTP_TIMEOUT_SECONDS: float = 20.0
    LLM_TIMEOUT_SECONDS: float = 60.0

    @property
    def allowed_origins(self) -> list[str]:
        return [o.strip() for o in self.ALLOWED_ORIGINS.split(",") if o.strip()]


settings = Settings()
