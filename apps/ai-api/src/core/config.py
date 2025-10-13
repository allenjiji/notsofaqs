from pydantic_settings import BaseSettings

class Settings(BaseSettings):
  OPENAI_API_KEY: str
  QDRANT_URL: str
  QDRANT_API_KEY: str
  ADMIN_API_KEY: str
  COLLECTION_PREFIX: str

settings = Settings()