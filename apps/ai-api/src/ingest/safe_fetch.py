"""URL validation for documents the service is asked to fetch.

Tenants supply the URLs, so "ingest this FAQ page" is an invitation to make
this service issue arbitrary HTTP requests from inside the private network.
The things worth protecting are the cloud instance-metadata endpoint and the
sibling services (Qdrant, the Rails gateway) that are only reachable from here.

A public hostname may resolve to a private address, so validation resolves the
name and inspects every address it maps to.
"""

import ipaddress
import socket
from urllib.parse import urlparse

ALLOWED_SCHEMES = {"http", "https"}
BLOCKED_HOSTNAMES = {"localhost", "metadata", "metadata.google.internal"}


class UnsafeUrlError(ValueError):
    """Raised when a URL must not be fetched."""


def _is_internal(ip: str) -> bool:
    addr = ipaddress.ip_address(ip)
    return (
        addr.is_private
        or addr.is_loopback
        or addr.is_link_local
        or addr.is_reserved
        or addr.is_multicast
        or addr.is_unspecified
    )


def validate_url(raw_url: str) -> str:
    """Return the URL if it is safe to fetch, else raise UnsafeUrlError."""
    if not raw_url or not raw_url.strip():
        raise UnsafeUrlError("empty URL")

    url = raw_url.strip()
    parsed = urlparse(url)

    if parsed.scheme not in ALLOWED_SCHEMES:
        raise UnsafeUrlError(f"scheme {parsed.scheme!r} is not allowed")

    hostname = parsed.hostname
    if not hostname:
        raise UnsafeUrlError("URL has no host")

    if hostname.lower() in BLOCKED_HOSTNAMES:
        raise UnsafeUrlError("host is blocked")

    try:
        infos = socket.getaddrinfo(hostname, None, proto=socket.IPPROTO_TCP)
    except socket.gaierror as exc:
        raise UnsafeUrlError("host does not resolve") from exc

    addresses = {info[4][0] for info in infos}
    if not addresses:
        raise UnsafeUrlError("host does not resolve")

    for ip in addresses:
        if _is_internal(ip):
            raise UnsafeUrlError(f"host resolves to the non-public address {ip}")

    return url


def is_safe_url(raw_url: str) -> bool:
    try:
        validate_url(raw_url)
        return True
    except UnsafeUrlError:
        return False
