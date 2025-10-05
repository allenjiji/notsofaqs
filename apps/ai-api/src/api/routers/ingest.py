from fastapi import APIRouter
from typing import List
from ..schemas import IngestItem
from ...ingest.loaders import load_url, load_pdf, load_markdown
from ...ingest.indexer import upsert_docs
from ...rag.chunking import splitter

router = APIRouter()

@router.post("/ingest")
async def ingest(items: List[IngestItem]):
  total_chunks = 0
  for item in items:
    docs = []
    if item.type == "url":
      docs = load_url(item.data)
    elif item.type == "pdf":
      docs = load_pdf(item.data)
    elif item.type == "md":
      docs = load_markdown(item.data)

    if docs:
      chunks = splitter.split_documents(docs)
      total_chunks += upsert_docs(item.tenant_id, chunks)

  return {"items_processed": len(items), "chunks_indexed": total_chunks}