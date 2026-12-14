"""Tenant identifiers become Qdrant collection names.

`tenant_id` arrives in the request body, so a tenant that can smuggle path or
separator characters into a collection name can address another tenant's data.
"""

import pytest

from src.store.qdrant import InvalidTenantError, collection_name_for

VALID = ["demo", "acme-corp", "a_b-9", "a" * 63]
INVALID = [
    "",
    "   ",
    "-leading-hyphen",
    "_leading-underscore",
    "a/b",               # path separator
    "../etc",            # traversal
    "tenant;drop",
    "tenant id",
    "a" * 64,            # over length
    "tenant\x00null",
]


@pytest.mark.parametrize("tenant_id", VALID)
def test_valid_tenant_ids_build_prefixed_names(tenant_id):
    assert collection_name_for(tenant_id) == f"tenant_{tenant_id}"


@pytest.mark.parametrize("tenant_id", INVALID)
def test_invalid_tenant_ids_are_refused(tenant_id):
    with pytest.raises(InvalidTenantError):
        collection_name_for(tenant_id)


def test_whitespace_and_case_are_normalised():
    # Normalised rather than refused, so that Demo and demo cannot become two
    # different collections for what a user means as one tenant.
    assert collection_name_for("  Demo  ") == "tenant_demo"
    assert collection_name_for("ACME-Corp") == "tenant_acme-corp"
