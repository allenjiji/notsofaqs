"""SSRF guard.

Tenants supply the URLs this service fetches, so these cases are the contract
that stops "ingest my FAQ page" from becoming "read the cloud metadata
endpoint" or "port-scan the private network".
"""

import pytest

from src.ingest.safe_fetch import UnsafeUrlError, is_safe_url, validate_url

PUBLIC_URLS = [
    "https://example.com/faq",
    "http://example.com/faq",
    "https://example.com/a/b?c=d#e",
]

BLOCKED_URLS = [
    # Loopback, in several spellings.
    "http://127.0.0.1:6333/collections",
    "http://localhost/admin",
    "http://[::1]/",
    "http://0.0.0.0/",
    # Cloud instance metadata: the classic SSRF prize.
    "http://169.254.169.254/latest/meta-data/",
    "http://metadata.google.internal/computeMetadata/v1/",
    # RFC1918 ranges.
    "http://10.0.0.5/internal",
    "http://192.168.1.1/",
    "http://172.16.0.1/",
    # Sibling services on the compose network.
    "http://qdrant:6333/collections",
    # Non-HTTP schemes.
    "file:///etc/passwd",
    "gopher://evil.example.com/",
    "ftp://example.com/x",
    "data:text/html,<script>alert(1)</script>",
    # Malformed.
    "not a url at all",
    "",
    "   ",
    "http://",
]


@pytest.mark.parametrize("url", PUBLIC_URLS)
def test_public_urls_are_allowed(url):
    assert validate_url(url) == url.strip()
    assert is_safe_url(url) is True


@pytest.mark.parametrize("url", BLOCKED_URLS)
def test_unsafe_urls_are_refused(url):
    assert is_safe_url(url) is False
    with pytest.raises(UnsafeUrlError):
        validate_url(url)


def test_refusal_reason_is_reported():
    with pytest.raises(UnsafeUrlError, match="scheme"):
        validate_url("file:///etc/passwd")

    with pytest.raises(UnsafeUrlError, match="non-public address"):
        validate_url("http://127.0.0.1/")
