from fastapi import APIRouter
from ..schemas import QueryIn
from ...rag.pipeline import answer_question

router = APIRouter()

@router.post("/query")
async def query(body: QueryIn):
    return answer_question(body.tenant_id, body.question)
