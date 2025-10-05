from langchain_openai import ChatOpenAI
from ..core.config import settings

def llm():
    return ChatOpenAI(model="gpt-4o-mini", temperature=0, api_key=settings.OPENAI_API_KEY)
