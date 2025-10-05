from pydantic_settings import BaseSettings

class Settings(BaseSettings):
  OPENAI_API_KEY: str
  QDRANT_URL: str = "http://qdrant:6333"
  COLLECTION_PREFIX: str = "notsofaq_"

settings = Settings()