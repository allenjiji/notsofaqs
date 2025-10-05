from typing import Dict, List
from langchain.schema import Document
from .retriever import retrieve_docs
from .generate import llm

def _build_context(docs: List[Document]) -> str:
    blocks = []
    for i, d in enumerate(docs, 1):
        snippet = d.page_content[:1000]  # keep short for day-1
        src = d.metadata.get("source")
        blocks.append(f"[{i}] {snippet}\n(Source: {src})")
    return "\n\n".join(blocks)

def _citations(docs: List[Document]) -> List[Dict]:
    return [{
        "n": i + 1,
        "source": d.metadata.get("source"),
        "title": d.metadata.get("title") or d.metadata.get("source"),
        "snippet": d.page_content[:240],
    } for i, d in enumerate(docs)]

def answer_question(tenant_id: str, question: str) -> Dict:
    try:
        docs = retrieve_docs(tenant_id, question, k=4)
    except Exception as e:
        # likely collection missing or empty
        return {
            "answer_html": "<p>No knowledge indexed for this tenant yet. Please ingest a URL, PDF, or Markdown first.</p>",
            "citations": [],
            "confidence": 0.0,
            "error": str(e),
        }

    if not docs:
        return {"answer_html": "<p>I don't know based on the docs.</p>", "citations": [], "confidence": 0.0}

    context = _build_context(docs)
    prompt = (
        "You are a precise support assistant. Answer ONLY using the provided context. "
        "If unknown, say you don't know. Respond in concise HTML and use [1], [2] markers.\n\n"
        f"Question: {question}\n\nContext:\n{context}\n\nAnswer:"
    )
    msg = llm().invoke(prompt)

    # simple heuristic; you can improve later
    confidence = 0.75 if len(docs) >= 2 else 0.6

    return {"answer_html": msg.content, "citations": _citations(docs), "confidence": confidence}
