"""Turn a source (URL, PDF, Markdown) into LangChain documents.

Every input here is tenant-supplied. The loaders therefore bound what they will
fetch, how much they will read, and where they will write.
"""

import base64
import binascii
import logging
import os
import tempfile
from typing import List

import requests
import trafilatura
from bs4 import BeautifulSoup
from langchain.schema import Document
from langchain_community.document_loaders import PyPDFLoader

from ..core.config import settings
from .safe_fetch import UnsafeUrlError, validate_url

logger = logging.getLogger(__name__)

# Sent when falling back to a plain HTTP fetch. Honest about what it is rather
# than impersonating a desktop browser.
USER_AGENT = "NotSoFAQsBot/1.0 (+knowledge-base ingestion)"


class DocumentTooLargeError(ValueError):
    """Raised when a source exceeds MAX_DOCUMENT_BYTES."""


def _decode_base64(data: str) -> bytes:
    """Decode a base64 payload, enforcing the size limit before decoding."""
    # 4 base64 chars encode 3 bytes, so check the encoded length first and
    # avoid materialising an oversized payload in memory at all.
    approximate_bytes = (len(data) * 3) // 4
    if approximate_bytes > settings.MAX_DOCUMENT_BYTES:
        raise DocumentTooLargeError(
            f"document is ~{approximate_bytes} bytes, over the "
            f"{settings.MAX_DOCUMENT_BYTES} byte limit"
        )

    try:
        raw = base64.b64decode(data, validate=True)
    except (binascii.Error, ValueError) as exc:
        raise ValueError("payload is not valid base64") from exc

    if len(raw) > settings.MAX_DOCUMENT_BYTES:
        raise DocumentTooLargeError(
            f"document is {len(raw)} bytes, over the "
            f"{settings.MAX_DOCUMENT_BYTES} byte limit"
        )

    return raw


def _fetch_with_requests(url: str) -> str | None:
    """Plain HTTP fetch, used when trafilatura extracts nothing."""
    try:
        response = requests.get(
            url,
            headers={"User-Agent": USER_AGENT},
            timeout=settings.HTTP_TIMEOUT_SECONDS,
            stream=True,
            allow_redirects=False,  # a redirect could point back at an internal address
        )
        response.raise_for_status()

        # Read with a cap rather than trusting Content-Length, which a server is
        # free to understate.
        chunks: list[bytes] = []
        total = 0
        for chunk in response.iter_content(chunk_size=65536):
            total += len(chunk)
            if total > settings.MAX_DOCUMENT_BYTES:
                logger.warning("Aborted fetch: response exceeded size limit")
                return None
            chunks.append(chunk)

        soup = BeautifulSoup(b"".join(chunks), "html.parser")
        for tag in soup(["script", "style", "noscript"]):
            tag.decompose()

        text = soup.get_text(separator=" ")
        return " ".join(text.split()) or None
    except requests.RequestException as exc:
        logger.warning("HTML fallback fetch failed: %s", type(exc).__name__)
        return None


def load_url(url: str, source_name: str | None = None) -> List[Document]:
    """Fetch a URL and extract its main text content."""
    try:
        safe_url = validate_url(url)
    except UnsafeUrlError as exc:
        logger.warning("Refused to fetch URL: %s", exc)
        return []

    text = None
    downloaded = trafilatura.fetch_url(safe_url)
    if downloaded:
        if len(downloaded) > settings.MAX_DOCUMENT_BYTES:
            logger.warning("Refused URL: document exceeds size limit")
            return []
        text = trafilatura.extract(downloaded)

    if not text:
        text = _fetch_with_requests(safe_url)

    if not text:
        logger.info("No text could be extracted from the URL")
        return []

    return [
        Document(
            page_content=text,
            metadata={"source": safe_url, "title": source_name or safe_url},
        )
    ]


def load_pdf(base64_data: str, source_name: str | None = None) -> List[Document]:
    """Load a base64-encoded PDF."""
    raw = _decode_base64(base64_data)

    # NamedTemporaryFile, not mktemp: mktemp returns a name and leaves a window
    # in which another process can create that path first.
    handle, tmp_path = tempfile.mkstemp(suffix=".pdf")
    try:
        with os.fdopen(handle, "wb") as fh:
            fh.write(raw)

        docs = PyPDFLoader(tmp_path).load()

        # PyPDFLoader records the temp path as the source, which is both
        # meaningless to a reader and a disclosure of server paths. Replace it
        # with the caller-supplied name, keeping the page number.
        label = source_name or "Uploaded PDF"
        for doc in docs:
            page = doc.metadata.get("page")
            doc.metadata = {
                "source": label,
                "title": f"{label} (p.{page + 1})" if isinstance(page, int) else label,
            }
        return docs
    finally:
        try:
            os.remove(tmp_path)
        except OSError:
            logger.warning("Could not remove temporary PDF file")


def load_markdown(base64_data: str, source_name: str | None = None) -> List[Document]:
    """Load base64-encoded Markdown or plain text."""
    raw = _decode_base64(base64_data)
    text = raw.decode("utf-8", errors="ignore")

    if not text.strip():
        return []

    # No temp file needed: this is already text in memory.
    label = source_name or "Uploaded document"
    return [Document(page_content=text, metadata={"source": label, "title": label})]
