from typing import Literal, Optional

from pydantic import BaseModel, Field, field_validator

from ..core.config import settings


class IngestItem(BaseModel):
    tenant_id: str = Field(min_length=1, max_length=63)
    type: Literal["url", "md", "pdf"]
    # Either a URL or a base64 payload, depending on `type`.
    data: str = Field(min_length=1)
    # Human-readable name for the document, shown in citations. For URLs the
    # URL itself is used when this is omitted; uploads have no inherent name,
    # so without it a citation cannot say which document it came from.
    source_name: Optional[str] = Field(default=None, max_length=300)


class IngestResponse(BaseModel):
    items_processed: int
    items_failed: int
    chunks_indexed: int


class QueryIn(BaseModel):
    tenant_id: str = Field(min_length=1, max_length=63)
    question: str = Field(min_length=1)

    @field_validator("question")
    @classmethod
    def bound_question_length(cls, value: str) -> str:
        """Reject oversized questions.

        An unbounded question is billed per token and is the cheapest way to
        run up cost against this endpoint.
        """
        question = value.strip()
        if not question:
            raise ValueError("question must not be blank")
        if len(question) > settings.MAX_QUESTION_CHARS:
            raise ValueError(
                f"question must be at most {settings.MAX_QUESTION_CHARS} characters"
            )
        return question


class Citation(BaseModel):
    n: int
    source: Optional[str] = None
    title: Optional[str] = None
    snippet: Optional[str] = None
    # Raw similarity score from the vector store, not a calibrated probability.
    score: Optional[float] = None
    # True when the answer referenced this source with a [n] marker.
    cited: bool = True


class QueryResponse(BaseModel):
    answer_html: str
    citations: list[Citation]
    confidence: float
    # False when the pipeline could not ground an answer in the documents.
    grounded: bool
