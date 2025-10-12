from pydantic_settings import BaseSettings

class Settings(BaseSettings):
  OPENAI_API_KEY: str
  QDRANT_URL: str = "http://qdrant:6333"
  QDRANT_API_KEY: str  # Read from environment variable
  COLLECTION_PREFIX: str = "tenant_"

settings = Settings()