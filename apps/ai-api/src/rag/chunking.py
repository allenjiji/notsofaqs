"""Chunking strategy.

Documents are split recursively on paragraph, then line, then word boundaries,
so a chunk tends to end at a natural break rather than mid-sentence. The
overlap carries a little context across the boundary, which matters when the
answer to a question straddles two chunks.

See docs/rag-pipeline.md for the trade-offs behind these numbers.
"""

from langchain.text_splitter import RecursiveCharacterTextSplitter

from ..core.config import settings


def build_splitter() -> RecursiveCharacterTextSplitter:
    return RecursiveCharacterTextSplitter(
        chunk_size=settings.CHUNK_SIZE,
        chunk_overlap=settings.CHUNK_OVERLAP,
        separators=["\n\n", "\n", ". ", " ", ""],
    )


# Module-level instance for callers that do not need their own.
splitter = build_splitter()
