from pydantic import BaseModel
from typing import Literal


class IngestItem(BaseModel):
    tenant_id: str
    type: Literal["url", "md", "pdf"]
    data: str

class QueryIn(BaseModel):
    tenant_id: str
    question: str