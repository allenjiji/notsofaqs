import tempfile
import base64
import os
import trafilatura
import requests
from bs4 import BeautifulSoup
from langchain.schema import Document
from langchain_community.document_loaders import PyPDFLoader


def load_url(url: str) -> list[Document]:
    """Load documents from a URL using trafilatura with BeautifulSoup fallback."""
    print(f"DEBUG: Loading URL: {url}")

    # Try trafilatura first
    html = trafilatura.fetch_url(url)
    print(f"DEBUG: HTML fetched: {len(html) if html else 0} characters")
    text = trafilatura.extract(html) if html else None
    print(f"DEBUG: Text extracted: {len(text) if text else 0} characters")

    # If trafilatura fails, try requests + BeautifulSoup
    if not text:
        print("DEBUG: Trafilatura failed, trying requests + BeautifulSoup")
        try:
            headers = {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
            }
            response = requests.get(url, headers=headers, timeout=30)
            response.raise_for_status()

            soup = BeautifulSoup(response.content, 'html.parser')

            # Remove script and style elements
            for script in soup(["script", "style"]):
                script.decompose()

            # Get text content
            text = soup.get_text()

            # Clean up whitespace
            lines = (line.strip() for line in text.splitlines())
            chunks = (phrase.strip() for line in lines for phrase in line.split("  "))
            text = ' '.join(chunk for chunk in chunks if chunk)

            print(f"DEBUG: BeautifulSoup extracted: {len(text) if text else 0} characters")

        except Exception as e:
            print(f"DEBUG: BeautifulSoup also failed: {e}")
            text = None

    if text:
        print(f"DEBUG: First 200 chars: {text[:200]}")
        return [Document(page_content=text, metadata={"source": url, "title": url})]
    print("DEBUG: No text extracted, returning empty list")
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
