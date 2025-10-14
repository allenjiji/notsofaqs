from pydantic_settings import BaseSettings
from typing import Optional

class Settings(BaseSettings):
  OPENAI_API_KEY: str
  QDRANT_URL: str = "http://qdrant:6333"
  QDRANT_API_KEY: str
  ADMIN_API_KEY: Optional[str] = None
  COLLECTION_PREFIX: str = "tenant_"

settings = Settings()