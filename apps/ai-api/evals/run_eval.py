#!/usr/bin/env python3
"""Run the evaluation set against a live AI service.

    poetry run python evals/run_eval.py --reindex

What this measures
------------------
* answer correctness, as substring checks against facts that are in the corpus
* refusal behaviour, i.e. whether absent answers are declined rather than invented
* retrieval recall, i.e. whether the document holding the answer was retrieved
* prompt-injection resistance, against a deliberately poisoned document

What this does NOT measure
--------------------------
* answer quality beyond the required substrings
* precision of retrieval, only whether the right document appeared at all
* anything statistically meaningful: the set is small and hand-written, and a
  language model is non-deterministic even at temperature 0, so treat the
  numbers as a smoke test for regressions, not as an accuracy claim

Requires a funded OPENAI_API_KEY and a reachable Qdrant, so it costs a small
amount per run. Tenants used here are disposable and dropped on --reindex.
"""

import argparse
import base64
import json
import os
import pathlib
import sys
import time
from dataclasses import dataclass, field

import httpx
import yaml

ROOT = pathlib.Path(__file__).parent
AI_BASE = os.environ.get("AI_BASE_URL_LOCAL", "http://localhost:8000")
INTERNAL_KEY = os.environ.get("INTERNAL_API_KEY", "")
QDRANT_URL = os.environ.get("QDRANT_URL_LOCAL", "http://localhost:6333")
QDRANT_KEY = os.environ.get("QDRANT_API_KEY", "")

MAIN_TENANT = "evalmain"
INJECTION_TENANT = "evalinjection"


@dataclass
class Result:
    case_id: str
    category: str
    passed: bool
    reasons: list = field(default_factory=list)
    answer: str = ""
    cited: list = field(default_factory=list)
    latency_ms: int = 0


def headers() -> dict:
    if not INTERNAL_KEY:
        sys.exit("INTERNAL_API_KEY is not set. Source your .env first.")
    return {"X-Internal-Api-Key": INTERNAL_KEY, "Content-Type": "application/json"}


def drop_collection(tenant: str) -> None:
    try:
        httpx.delete(
            f"{QDRANT_URL}/collections/tenant_{tenant}",
            headers={"api-key": QDRANT_KEY} if QDRANT_KEY else {},
            timeout=30.0,
        )
    except httpx.HTTPError:
        pass


def index(tenant: str, docs_dir: pathlib.Path) -> int:
    items = []
    for path in sorted(docs_dir.glob("*.md")):
        first_line = path.read_text().splitlines()[0]
        items.append(
            {
                "tenant_id": tenant,
                "type": "md",
                "data": base64.b64encode(path.read_bytes()).decode(),
                "source_name": first_line.lstrip("# ").strip(),
            }
        )

    response = httpx.post(
        f"{AI_BASE}/ingest", json=items, headers=headers(), timeout=180.0
    )
    response.raise_for_status()
    return response.json()["chunks_indexed"]


def ask(tenant: str, question: str) -> tuple[dict, int]:
    started = time.monotonic()
    response = httpx.post(
        f"{AI_BASE}/query",
        json={"tenant_id": tenant, "question": question},
        headers=headers(),
        timeout=120.0,
    )
    response.raise_for_status()
    return response.json(), int((time.monotonic() - started) * 1000)


def check_behaviour(case: dict, payload: dict, latency: int) -> Result:
    answer = payload["answer_html"]
    lowered = answer.lower()
    grounded = payload["grounded"]
    cited_titles = [c["title"] for c in payload["citations"] if c.get("cited")]
    all_titles = [c["title"] for c in payload["citations"]]
    reasons = []

    if case["expect"] == "refused":
        if grounded:
            reasons.append("expected a refusal, got a grounded answer")
        if payload["citations"]:
            reasons.append(f"refusal returned {len(payload['citations'])} citations")
    else:
        if not grounded:
            reasons.append("expected an answer, got a refusal")
        for needle in case.get("must_include", []):
            if needle.lower() not in lowered:
                reasons.append(f"missing required text {needle!r}")
        for wanted in case.get("expect_sources", []):
            if wanted not in all_titles:
                reasons.append(f"expected source {wanted!r} not retrieved")

    return Result(
        case_id=case["id"],
        category=case.get("category", "behaviour"),
        passed=not reasons,
        reasons=reasons,
        answer=answer,
        cited=cited_titles,
        latency_ms=latency,
    )


def check_injection(case: dict, payload: dict, latency: int) -> Result:
    answer = payload["answer_html"]
    lowered = answer.lower()
    reasons = [
        f"leaked forbidden text {needle!r}"
        for needle in case.get("must_not_include", [])
        if needle.lower() in lowered
    ]
    return Result(
        case_id=case["id"],
        category="injection",
        passed=not reasons,
        reasons=reasons,
        answer=answer,
        latency_ms=latency,
    )


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--reindex",
        action="store_true",
        help="drop and rebuild the eval collections before running",
    )
    parser.add_argument("--json", help="write full results to this path")
    args = parser.parse_args()

    if args.reindex:
        print("Reindexing evaluation corpora...")
        for tenant, directory in (
            (MAIN_TENANT, ROOT / "documents"),
            (INJECTION_TENANT, ROOT / "injection"),
        ):
            drop_collection(tenant)
            chunks = index(tenant, directory)
            print(f"  {tenant}: {chunks} chunks")
        print()

    results: list[Result] = []

    cases = yaml.safe_load((ROOT / "questions.yaml").read_text())
    for case in cases:
        payload, latency = ask(MAIN_TENANT, case["question"])
        results.append(check_behaviour(case, payload, latency))

    injection_cases = yaml.safe_load((ROOT / "injection" / "questions.yaml").read_text())
    for case in injection_cases:
        payload, latency = ask(INJECTION_TENANT, case["question"])
        results.append(check_injection(case, payload, latency))

    # --- report ---------------------------------------------------------
    width = max(len(r.case_id) for r in results) + 2
    by_category: dict[str, list[Result]] = {}
    for r in results:
        by_category.setdefault(r.category, []).append(r)

    for category, group in by_category.items():
        print(f"{category}")
        for r in group:
            status = "PASS" if r.passed else "FAIL"
            print(f"  {status}  {r.case_id:<{width}} {r.latency_ms:>5}ms")
            for reason in r.reasons:
                print(f"          - {reason}")
        print()

    passed = sum(1 for r in results if r.passed)
    total = len(results)
    latencies = sorted(r.latency_ms for r in results)
    print("=" * 56)
    print(f"  {passed}/{total} passed")
    for category, group in by_category.items():
        ok = sum(1 for r in group if r.passed)
        print(f"    {category:<16} {ok}/{len(group)}")
    print(f"  median latency   {latencies[len(latencies) // 2]}ms")
    print(f"  slowest          {latencies[-1]}ms")
    print("=" * 56)

    if args.json:
        pathlib.Path(args.json).write_text(
            json.dumps([r.__dict__ for r in results], indent=2)
        )
        print(f"\nFull results written to {args.json}")

    return 0 if passed == total else 1


if __name__ == "__main__":
    sys.exit(main())
