"""Question in, grounded answer plus citations out."""

import logging
import re
from typing import Dict, List, Set

from langchain.schema import Document

from ..core.config import settings
from .generate import SYSTEM_PROMPT, llm
from .retriever import CollectionMissingError, retrieve_docs

logger = logging.getLogger(__name__)

NO_KNOWLEDGE_HTML = (
    "<p>No documents have been indexed for this workspace yet. "
    "Add a knowledge base source first.</p>"
)
NO_MATCH_HTML = "<p>I don't know based on the available documents.</p>"
ERROR_HTML = "<p>Something went wrong while answering. Please try again.</p>"


def _build_context(docs: List[Document]) -> str:
    """Render retrieved chunks as numbered, clearly delimited blocks.

    Each chunk is wrapped in its own tagged element so the model can tell where
    one source ends and the next begins, and so instruction-like text inside a
    document reads as content rather than as part of the surrounding prompt.
    """
    blocks = []
    for i, doc in enumerate(docs, 1):
        snippet = doc.page_content[: settings.CONTEXT_CHARS_PER_CHUNK]
        source = doc.metadata.get("source") or "unknown"
        blocks.append(
            f'<source id="{i}" origin="{source}">\n{snippet}\n</source>'
        )
    return "<context>\n" + "\n\n".join(blocks) + "\n</context>"


# Matches the [1] / [2] markers the model is instructed to emit.
_MARKER = re.compile(r"\[(\d{1,2})\]")


def _cited_markers(answer_html: str, max_n: int) -> Set[int]:
    """Which source numbers the answer actually referenced."""
    return {
        n
        for n in (int(m) for m in _MARKER.findall(answer_html))
        if 1 <= n <= max_n
    }


def _citations(docs: List[Document], cited: Set[int]) -> List[Dict]:
    """Build the citation list.

    Numbering stays aligned with the context blocks the model was shown, so a
    [2] in the answer still resolves to source 2. Rather than renumbering or
    dropping entries, each carries a `cited` flag: retrieval returns the top k
    chunks whether or not the answer used them all, and presenting every one as
    a citation overstates how grounded the answer is.
    """
    return [
        {
            "n": i,
            "source": doc.metadata.get("source"),
            "title": doc.metadata.get("title") or doc.metadata.get("source"),
            "snippet": doc.page_content[: settings.CITATION_SNIPPET_CHARS],
            "score": doc.metadata.get("score"),
            # When the model emitted no markers at all, treat every retrieved
            # chunk as supporting evidence rather than claiming none did.
            "cited": (i in cited) if cited else True,
        }
        for i, doc in enumerate(docs, 1)
    ]


def answer_question(tenant_id: str, question: str) -> Dict:
    """Retrieve, then answer strictly from what was retrieved."""
    try:
        docs = retrieve_docs(tenant_id, question, k=settings.RETRIEVAL_TOP_K)
    except CollectionMissingError:
        # Expected for a workspace with nothing indexed yet.
        return {
            "answer_html": NO_KNOWLEDGE_HTML,
            "citations": [],
            "confidence": 0.0,
            "grounded": False,
        }
    except Exception:
        # Never return the exception text: it carries internal hostnames,
        # collection names and library internals.
        logger.exception("Retrieval failed for tenant %s", tenant_id)
        return {
            "answer_html": ERROR_HTML,
            "citations": [],
            "confidence": 0.0,
            "grounded": False,
        }

    if not docs:
        return {
            "answer_html": NO_MATCH_HTML,
            "citations": [],
            "confidence": 0.0,
            "grounded": False,
        }

    context = _build_context(docs)
    user_prompt = f"{context}\n\nQuestion: {question}"

    try:
        message = llm().invoke(
            [("system", SYSTEM_PROMPT), ("human", user_prompt)]
        )
    except Exception:
        logger.exception("Generation failed for tenant %s", tenant_id)
        return {
            "answer_html": ERROR_HTML,
            "citations": [],
            "confidence": 0.0,
            "grounded": False,
        }

    answer_html = (message.content or "").strip() or NO_MATCH_HTML

    # The model was told to emit this exact sentence when the context does not
    # answer the question. Detecting it lets callers distinguish "no evidence"
    # from a real answer, and keeps unsupported citations off the response.
    refused = "i don't know based on the available documents" in answer_html.lower()

    cited = _cited_markers(answer_html, len(docs))

    return {
        # Normalise the refusal to the canonical HTML so callers render one
        # consistent message rather than whatever prose the model emitted.
        "answer_html": NO_MATCH_HTML if refused else answer_html,
        "citations": [] if refused else _citations(docs, cited),
        "confidence": 0.0 if refused else _confidence(docs),
        "grounded": not refused,
    }


def _confidence(docs: List[Document]) -> float:
    """A coarse signal derived from retrieval scores, not a probability.

    Reported so callers can show "weak match" style hints. It is deliberately
    simple; see docs/rag-pipeline.md for what would be needed to make this a
    calibrated number.
    """
    scores = [d.metadata.get("score") for d in docs if d.metadata.get("score") is not None]
    if not scores:
        return 0.5
    return round(min(1.0, max(0.0, sum(scores) / len(scores))), 3)
