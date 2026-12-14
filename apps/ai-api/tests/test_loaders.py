"""Document loaders: size limits and payload validation."""

import base64

import pytest

from src.core.config import settings
from src.ingest.loaders import DocumentTooLargeError, load_markdown, load_url


def b64(text: str) -> str:
    return base64.b64encode(text.encode()).decode()


def test_markdown_loads_with_caller_supplied_name():
    docs = load_markdown(b64("# Title\n\nBody text."), source_name="Shipping Policy")
    assert len(docs) == 1
    assert "Body text." in docs[0].page_content
    # The name matters: a citation that cannot say which document it came from
    # is not a citation.
    assert docs[0].metadata["source"] == "Shipping Policy"


def test_markdown_falls_back_to_a_generic_label():
    docs = load_markdown(b64("content"))
    assert docs[0].metadata["source"] == "Uploaded document"


def test_blank_markdown_yields_no_documents():
    assert load_markdown(b64("   \n\n  ")) == []


def test_invalid_base64_is_rejected():
    with pytest.raises(ValueError, match="base64"):
        load_markdown("this is not base64!!!")


def test_oversized_payload_is_rejected_before_decoding():
    # Build an encoded payload past the limit without allocating the decoded
    # form, which is the point of checking the encoded length first.
    oversized = "A" * (((settings.MAX_DOCUMENT_BYTES * 4) // 3) + 8)
    with pytest.raises(DocumentTooLargeError):
        load_markdown(oversized)


def test_payload_at_the_limit_is_accepted():
    payload = "x" * 1024
    docs = load_markdown(b64(payload))
    assert len(docs) == 1


def test_load_url_refuses_internal_addresses_without_fetching():
    # Returns empty rather than raising: one bad source in a batch should not
    # discard the rest. No network call happens because validation precedes it.
    assert load_url("http://169.254.169.254/latest/meta-data/") == []
    assert load_url("http://localhost:6333/collections") == []
    assert load_url("file:///etc/passwd") == []
