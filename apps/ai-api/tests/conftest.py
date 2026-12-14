"""Test configuration.

The settings object reads required credentials from the environment at import
time, so placeholders are injected before any application module is imported.
No test in this suite makes a network call.
"""

import os

os.environ.setdefault("OPENAI_API_KEY", "sk-test-not-a-real-key")
os.environ.setdefault("QDRANT_API_KEY", "test-qdrant-key")
os.environ.setdefault("QDRANT_URL", "http://qdrant.invalid:6333")
os.environ.setdefault("INTERNAL_API_KEY", "test-internal-key")
os.environ.setdefault("ADMIN_API_KEY", "test-admin-key")

import pytest


@pytest.fixture
def internal_key() -> str:
    return os.environ["INTERNAL_API_KEY"]


@pytest.fixture
def admin_key() -> str:
    return os.environ["ADMIN_API_KEY"]
