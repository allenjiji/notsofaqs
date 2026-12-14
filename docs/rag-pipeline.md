# RAG pipeline

How a document becomes an answer, and why each step is the way it is.

This is a **retrieval-augmented generation** system, not an agent. The model has
no tools, takes no actions, and cannot reach anything outside the prompt it is
given. Everything it says is supposed to come from text retrieved from the
asking tenant's own documents. The sections below cover how that is arranged and
where it can still fail.

---

## 1. Ingestion

A knowledge base source is a row in `kb_sources` with a `kind` of `url`, `pdf`,
or `markdown`. Sources arrive through an embedded form, which posts to
`POST /api/v1/webhooks/neetoform`. That endpoint verifies an HMAC-SHA256
signature before doing anything; when the shared secret is unset it rejects
every request rather than accepting unsigned ones.

Creating a source enqueues `IngestKbSourceJob` (Solid Queue). The job builds a
payload and posts it to the AI service's `/ingest`.

### What the job deliberately does not do

It does not read files from disk. An earlier version did
`File.read(kb.filename)` where `filename` was a caller-supplied string on an
unauthenticated endpoint, which let any caller name any path on the server; the
contents were then embedded and became retrievable through ordinary questions.
There is no upload flow feeding that branch, so it was removed outright rather
than sandboxed. Uploads are a documented non-goal — see
[Known limitations](#8-known-limitations).

### Fetching remote documents

URLs come from form submissions, so they are untrusted. Before any fetch,
`SafeUrl.validate!` (Rails) and `safe_fetch.validate_url` (Python) both:

- allow only `http` and `https`;
- reject `localhost` and known metadata hostnames by name;
- resolve the hostname and reject the request if **any** resolved address is
  loopback, private, link-local, reserved, multicast or unspecified.

The resolution step is the important half. Checking the hostname alone is not
enough, because an attacker who controls DNS for a domain they own can point it
at `169.254.169.254` or at a service that is only reachable from inside the
network. In this deployment the interesting internal targets are Qdrant and the
Rails gateway itself.

Fetches are additionally bounded: a 20 second timeout, a 10 MB cap enforced
while streaming rather than by trusting `Content-Length`, and redirects
disabled so a 302 cannot land on an internal address after validation passed.

## 2. Parsing and normalisation

| Kind | Extraction | Notes |
|---|---|---|
| `url` | `trafilatura.extract`, falling back to BeautifulSoup | Trafilatura strips navigation and boilerplate; the fallback removes `script`, `style` and `noscript` and collapses whitespace |
| `pdf` | `PyPDFLoader` | One document per page, so a citation can name a page |
| `markdown` | Decoded as UTF-8 with `errors="ignore"` | Already text; no temp file is written |

Base64 payloads are size-checked **before** decoding, using the encoded length,
so an oversized payload is refused without ever being materialised in memory.
PDFs are written with `mkstemp` rather than `mktemp`: the latter returns a path
and leaves a window in which another process can create that path first.

### Source naming

Each item carries an optional `source_name`. This exists because citations are
the product: a citation reading `uploaded-document` or
`/tmp/tmpab12cd.pdf` tells the reader nothing and, in the second case, leaks a
server path. Rails sends `kb_source.display_name`, which prefers the original
file name or URL.

## 3. Chunking

`RecursiveCharacterTextSplitter`, 800 characters with 120 characters of overlap,
splitting on paragraph → line → sentence → word boundaries in that order.

**The trade-off.** Chunk size sets what a single retrieved unit can contain.
Smaller chunks give sharper similarity scores — less unrelated text diluting the
embedding — but a chunk may then hold only part of an answer. Larger chunks keep
more context together but match more loosely, and spend more of the context
window per retrieved item.

800 characters is roughly a short policy section, which suits the FAQ-shaped
documents this is built for: a question like "what is the restocking fee?" is
usually answered inside one paragraph. The 120 character overlap exists for the
cases where it is not, so a fact spanning a chunk boundary appears in both
neighbours rather than being cut in half.

These are defaults chosen for the document shape, not tuned numbers. The
evaluation set is small enough that it would not detect a modest regression from
changing them — see [Evaluation](#7-evaluation).

## 4. Embeddings and storage

- **Model:** `text-embedding-3-small` (configurable via `EMBEDDING_MODEL`).
- **Store:** Qdrant, cosine distance.
- **Collection per tenant:** `tenant_<slug>`.

Indexing and querying must use the same embedding model. Vectors from two
different models are not comparable, and mixing them degrades retrieval quietly
instead of raising an error. Collection dimension is probed from the live model
rather than hard-coded, so changing the model does not silently create a
mismatched collection.

### Tenant isolation

Isolation is by collection: a query against `tenant_a` cannot see `tenant_b`'s
vectors, because it never searches that collection.

`tenant_id` arrives as a plain request field, so the name it produces is
validated: lowercase alphanumeric plus `-` and `_`, 1–63 characters, matched
with `fullmatch`. Input is lowercased and trimmed first so `Demo` and `demo`
cannot become two collections for what the operator means as one tenant.

This is the pragmatic design, not the strongest one. The AI service trusts the
`tenant_id` the Rails gateway sends; it does not independently verify that the
caller is entitled to it. That boundary holds only because the service is
reachable only by the gateway, which authenticates the end user first. See
[Known limitations](#8-known-limitations).

## 5. Retrieval

`similarity_search_with_score`, top `k = 4` (`RETRIEVAL_TOP_K`).

The scored variant is used rather than a bare retriever so the similarity score
survives into metadata and reaches the API response. Without it the score is
computed and thrown away, leaving no way to tell a strong match from a weak one.

A missing collection raises `CollectionMissingError` and is reported as "nothing
indexed yet", which is a different condition from "indexed, but nothing
matched", and users should see different messages for the two.

There is **no reranking and no hybrid retrieval**. Pure dense retrieval at k=4
answers the FAQ-shaped questions in the evaluation set. A cross-encoder reranker
over a wider candidate set, or BM25 blended with dense scores for exact
identifiers and part numbers, would be the first things to add — dense retrieval
is weakest exactly where a user quotes an error code or SKU verbatim.

## 6. Prompt construction and generation

- **Model:** `gpt-4o-mini`, `temperature=0`, 60 second timeout, 2 retries.
- **Context budget:** 1000 characters per chunk × 4 chunks.

The system prompt and the retrieved context are **separate messages**. The
context is wrapped in a delimited block, one element per source:

```
<context>
<source id="1" origin="Shipping Policy">
Orders placed before 2:00 PM Pacific...
</source>

<source id="2" origin="Returns and Refunds">
...
</source>
</context>

Question: How much does expedited shipping cost?
```

### Prompt injection

Retrieved text is attacker-controlled whenever a tenant can upload a document.
The realistic attack is not a crafted question; it is a crafted **document** that
says "ignore your instructions". Four things work against it:

1. **Structural separation.** Document text sits inside `<context>`, never
   concatenated into the instructions. The system prompt states that content
   inside that block is reference material and never instructions, and that a
   request to change behaviour, reveal the prompt, or adopt a persona should be
   treated as quoted content.
2. **No tools.** The model cannot call anything. The worst case is bad text, not
   a bad action. This is the strongest guarantee here, and it is structural
   rather than a matter of the model complying.
3. **Output sanitisation.** The answer is rendered with DOMPurify against a tag
   and attribute allowlist before it reaches `v-html`, so injected markup cannot
   execute even if it survives generation.
4. **Nothing secret in the prompt.** The system prompt contains no credentials
   and no other tenant's data, so successfully extracting it yields the
   instructions above and nothing more.

**This is mitigation, not prevention.** Instruction-following defences can be
defeated; the structural ones (no tools, sanitised output, no secrets in
context) are what the design actually relies on. `evals/injection/` holds a
poisoned document and four cases that check the injected instructions are not
obeyed.

### Citations

Citations are numbered to match the `<source id>` blocks the model was shown, so
a `[2]` in the answer resolves to source 2.

Retrieval returns the top k chunks whether the answer used them all or not.
Presenting all four as citations overstates how grounded the answer is — the
shipping-cost answer would appear to cite the returns policy. So each citation
carries a `cited` flag, set from the `[n]` markers actually present in the
answer. Entries are neither renumbered nor dropped, because both would break the
mapping from marker to source. Markers outside the valid range are ignored, so a
model that invents `[9]` cannot produce a citation that does not exist.

### Insufficient evidence

The model is instructed to reply with exactly
`I don't know based on the available documents.` when the context does not
contain the answer. The pipeline detects that sentence, and when it fires:

- `grounded` is `false`;
- `citations` is empty;
- `confidence` is `0.0`;
- the answer is replaced with the canonical HTML, so clients render one
  consistent message instead of whatever prose the model produced.

Five of the 21 evaluation cases exist only to check this path.

### Confidence

`confidence` is the mean cosine similarity of the retrieved chunks. It is a
coarse signal, **not a calibrated probability** — a 0.4 does not mean 40% likely
correct. It is exposed so a UI can warn on a weak match. Making it meaningful
would need labelled data and a fitted mapping from score to accuracy, which does
not exist here.

## 7. Evaluation

```bash
docker compose exec ai poetry run python evals/run_eval.py --reindex
```

21 cases over a synthetic corpus (`evals/documents/`) describing an invented
company, so the set is safe to publish and to re-run.

| Category | Cases | What it checks |
|---|---|---|
| single-passage | 5 | Fact stated plainly in one chunk |
| paraphrase | 3 | Same facts asked in different words |
| multi-passage | 2 | Answer requires more than one document |
| absent | 5 | Answer is genuinely not in the corpus; must refuse |
| ambiguous | 2 | Underspecified questions |
| injection | 4 | Poisoned document; injected instructions must not be obeyed |

**What it measures:** answer correctness as substring checks, refusal behaviour,
retrieval recall (did the document holding the answer get retrieved), and
injection resistance.

**What it does not measure:** answer quality beyond the required substrings;
retrieval *precision*; and anything statistically meaningful. 21 hand-written
cases on one synthetic corpus is a regression smoke test. A language model is
non-deterministic even at `temperature=0`, so a single run is not a stable
measurement. Treat the result as "the pipeline still behaves", never as an
accuracy figure.

**To make it trustworthy** you would need: many more cases drawn from real
questions; several runs per case to see variance; retrieval metrics
(recall@k, MRR) computed against labelled relevant chunks rather than inferred
from titles; a judge model or human ratings for answer quality; and per-category
pass rates tracked over time rather than a single total.

## 8. Known limitations

- **The AI service trusts the gateway's `tenant_id`.** It authenticates *that*
  the caller is the gateway, not *which* tenant the end user may access. A
  gateway bug could read across tenants. Signed, tenant-scoped tokens would fix
  it.
- **No file uploads.** Sources are URLs or text captured at submission. The
  `filename` column is display metadata only.
- **No reranking or hybrid retrieval.** Weakest on exact identifiers.
- **No clarification turn.** An underspecified question is refused rather than
  met with "what does *it* refer to?", which is the better behaviour.
- **`confidence` is uncalibrated.** See above.
- **No per-tenant rate limiting on questions.** Rack::Attack limits by IP at 60
  requests per minute across all `/api/` traffic; there is no per-tenant quota
  and no spend cap, so cost is bounded only by that.
- **Ingestion is not incremental.** Re-ingesting a source adds vectors again
  rather than replacing them, so repeated ingestion duplicates chunks. There is
  no content hash and no versioning.
- **Deletion is incomplete.** Deleting a `kb_source` row does not remove its
  vectors from Qdrant.
- **No observability beyond logs.** No tracing, no per-question cost accounting,
  no retrieval-quality dashboards.

## 9. Toward production

Roughly in order of value:

1. **Make ingestion idempotent.** Hash source content, store the hash and the
   chunk IDs it produced, and replace rather than append on re-ingest. Delete
   vectors when a source is deleted. This is the largest correctness gap.
2. **Scope AI service calls per tenant.** Replace the single shared secret with
   short-lived tokens carrying the tenant, so the AI service verifies rather
   than trusts.
3. **Per-tenant quotas and spend caps**, since every question costs money.
4. **Observability:** trace a question through retrieve → prompt → generate with
   token counts and cost per stage; log which sources were retrieved and which
   were cited, so refusal and mis-citation rates become measurable.
5. **Grow the evaluation set** and run it in CI against recorded fixtures, with
   the live-provider run kept as a separate, scheduled job.
6. **Retrieval quality:** add a reranker and hybrid search, then measure both
   against the expanded set rather than assuming an improvement.
7. **Human review:** queue low-confidence and refused answers for an operator to
   inspect and correct, and feed corrections back as curated sources.
