import tempfile
import base64
import os
import trafilatura
from langchain.schema import Document
from langchain_community.document_loaders import PyPDFLoader


def load_url(url: str) -> list[Document]:
    """Load documents from a URL using trafilatura."""
    html = trafilatura.fetch_url(url)
    text = trafilatura.extract(html) if html else None
    if text:
        return [Document(page_content=text, metadata={"source": url, "title": url})]
    return []


def load_pdf(base64_data: str) -> list[Document]:
    """Load documents from base64-encoded PDF data."""
    tmp_path = tempfile.mktemp(suffix=".pdf")
    with open(tmp_path, "wb") as f:
        f.write(base64.b64decode(base64_data))

    docs = PyPDFLoader(tmp_path).load()
    os.remove(tmp_path)
    return docs


def load_markdown(base64_data: str) -> list[Document]:
    """Load documents from base64-encoded Markdown data."""
    tmp_path = tempfile.mktemp(suffix=".md")
    with open(tmp_path, "wb") as f:
        f.write(base64.b64decode(base64_data))

    with open(tmp_path, "r", encoding="utf-8", errors="ignore") as f:
        text = f.read()

    docs = [Document(page_content=text, metadata={"source": os.path.basename(tmp_path)})]
    os.remove(tmp_path)
    return docs
