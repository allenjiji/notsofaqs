from fastapi import APIRouter, Depends, HTTPException, status

from ...rag.pipeline import answer_question
from ...store.qdrant import InvalidTenantError
from ..deps import require_internal_key
from ..schemas import QueryIn, QueryResponse

router = APIRouter()


@router.post("/query", response_model=QueryResponse)
async def query(
    body: QueryIn,
    _auth: dict = Depends(require_internal_key),
) -> QueryResponse:
    """Answer a question from the tenant's indexed documents."""
    try:
        result = answer_question(body.tenant_id, body.question)
    except InvalidTenantError as exc:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail=str(exc)
        ) from exc

    return QueryResponse(**result)
