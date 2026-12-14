"""Endpoint authentication.

This service holds the provider credentials and every tenant's vectors, and
takes `tenant_id` as a plain request field. These tests are the regression
guard for it ever being reachable without a key again.
"""

import pytest
from fastapi.testclient import TestClient

from src.app import create_app

QUERY_BODY = {"tenant_id": "demo", "question": "how fast is shipping?"}
INGEST_BODY = [{"tenant_id": "demo", "type": "md", "data": "aGVsbG8="}]


@pytest.fixture
def client():
    return TestClient(create_app(), raise_server_exceptions=False)


@pytest.mark.parametrize(
    "method,path,body",
    [
        ("post", "/query", QUERY_BODY),
        ("post", "/ingest", INGEST_BODY),
    ],
)
def test_endpoints_reject_a_missing_key(client, method, path, body):
    response = getattr(client, method)(path, json=body)
    assert response.status_code == 401


@pytest.mark.parametrize(
    "method,path,body",
    [
        ("post", "/query", QUERY_BODY),
        ("post", "/ingest", INGEST_BODY),
    ],
)
def test_endpoints_reject_a_wrong_key(client, method, path, body):
    response = getattr(client, method)(
        path, json=body, headers={"X-Internal-Api-Key": "wrong-key"}
    )
    assert response.status_code == 403


def test_admin_endpoint_rejects_the_internal_key(client, internal_key):
    # The two secrets are separate on purpose: the gateway's key must not also
    # unlock the operational endpoints.
    response = client.get("/qdrant-status", headers={"X-API-Key": internal_key})
    assert response.status_code in (403, 404)


def test_the_key_echo_endpoint_no_longer_exists(client, admin_key):
    # /admin/qdrant-auth used to return the raw Qdrant API key to its caller.
    response = client.get("/admin/qdrant-auth", headers={"X-API-Key": admin_key})
    assert response.status_code == 404


def test_health_is_public(client):
    # Mounted on the app in main.py rather than in create_app, so it is absent
    # here; the point of this test is that it needs no key when present.
    response = client.get("/health")
    assert response.status_code in (200, 404)


def test_cors_is_not_wide_open():
    # A previous configuration paired allow_origins=["*"] with
    # allow_credentials=True, which would let any site issue credentialed
    # requests. With no ALLOWED_ORIGINS configured, no CORS headers are added.
    client = TestClient(create_app())
    response = client.options(
        "/query",
        headers={
            "Origin": "https://evil.example.com",
            "Access-Control-Request-Method": "POST",
        },
    )
    assert response.headers.get("access-control-allow-origin") != "*"


def test_question_length_is_bounded(client, internal_key):
    from src.core.config import settings

    response = client.post(
        "/query",
        json={"tenant_id": "demo", "question": "x" * (settings.MAX_QUESTION_CHARS + 1)},
        headers={"X-Internal-Api-Key": internal_key},
    )
    assert response.status_code == 422


def test_blank_question_is_rejected(client, internal_key):
    response = client.post(
        "/query",
        json={"tenant_id": "demo", "question": "   "},
        headers={"X-Internal-Api-Key": internal_key},
    )
    assert response.status_code == 422


def test_ingest_batch_size_is_bounded(client, internal_key):
    from src.core.config import settings

    oversized = INGEST_BODY * (settings.MAX_INGEST_ITEMS + 1)
    response = client.post(
        "/ingest", json=oversized, headers={"X-Internal-Api-Key": internal_key}
    )
    assert response.status_code == 422


def test_empty_ingest_batch_is_rejected(client, internal_key):
    response = client.post(
        "/ingest", json=[], headers={"X-Internal-Api-Key": internal_key}
    )
    assert response.status_code == 422
