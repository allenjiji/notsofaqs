import logging
from typing import List

from fastapi import APIRouter, Depends, HTTPException, status

from ...core.config import settings
from ...ingest.indexer import upsert_docs
from ...ingest.loaders import DocumentTooLargeError, load_markdown, load_pdf, load_url
from ...rag.chunking import splitter
from ...store.qdrant import InvalidTenantError
from ..deps import require_internal_key
from ..schemas import IngestItem, IngestResponse

logger = logging.getLogger(__name__)

router = APIRouter()


@router.post("/ingest", response_model=IngestResponse)
async def ingest(
    items: List[IngestItem],
    _auth: dict = Depends(require_internal_key),
) -> IngestResponse:
    """Index one or more sources into a tenant's collection.

    Partial failure is reported rather than raised: one unreachable URL in a
    batch should not discard the documents that loaded successfully.
    """
    if not items:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail="no items supplied",
        )

    if len(items) > settings.MAX_INGEST_ITEMS:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=f"at most {settings.MAX_INGEST_ITEMS} items per request",
        )

    total_chunks = 0
    failed = 0

    for item in items:
        try:
            if item.type == "url":
                docs = load_url(item.data, item.source_name)
            elif item.type == "pdf":
                docs = load_pdf(item.data, item.source_name)
            else:
                docs = load_markdown(item.data, item.source_name)

            if not docs:
                failed += 1
                continue

            chunks = splitter.split_documents(docs)
            total_chunks += upsert_docs(item.tenant_id, chunks)
        except InvalidTenantError as exc:
            raise HTTPException(
                status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(exc)
            ) from exc
        except DocumentTooLargeError:
            logger.warning("Rejected oversized document for tenant %s", item.tenant_id)
            failed += 1
        except Exception:
            # Log the detail, return only a count: the exception text would
            # expose internal hostnames and library internals.
            logger.exception("Ingest failed for a %s item", item.type)
            failed += 1

    # Every item failing is a server-side problem (bad provider credentials, an
    # unreachable vector store), not a successful no-op. Returning 200 here let
    # a fully broken pipeline look healthy to the caller and to monitoring.
    if failed == len(items):
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="no items could be indexed",
        )

    return IngestResponse(
        items_processed=len(items) - failed,
        items_failed=failed,
        chunks_indexed=total_chunks,
    )
