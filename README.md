# NotSoFAQs

An FAQ page answers the questions you thought of in advance. The ones people
actually ask are more specific, and the answer is usually buried two paragraphs
into a policy document.

NotSoFAQs answers those — from your own documents, showing the passages the
answer came from, and saying plainly that it doesn't know when the documents
don't cover it.

Works on a public site or over internal tooling docs: anywhere the answer
exists in writing but nobody can find it.

> **Status: local demo.** This is not deployed. Everything below runs on your
> machine with `docker compose up`. The screenshots were captured from that
> local stack. There are no users, no uptime figures and no production metrics
> to report, and none are claimed.

> **On the name.** This was called **AskAway** for most of its life. The
> user-facing parts now say NotSoFAQs, but the old name is still woven through
> the infrastructure — Docker container names (`askaway-rails`, `askaway-api`),
> the `getaskaway.com` domain in the route constraints, and the `askaway_*`
> database identifiers. Those were left alone deliberately: renaming working
> infrastructure to tidy up a label is a good way to break something for no
> benefit. If you see AskAway in the code, it is the same project.

---

## The problem

"I ordered at 4pm on Friday, when does it actually ship?" is not on any FAQ
page. The answer exists — it is split across a cutoff time in one paragraph and
a weekend rule in another — but the person asking does not know which page to
read, and would not read it if they did.

A general chatbot will answer that question confidently and sometimes wrongly,
which is worse than not answering. In support, an invented refund window does
not just disappoint someone; it creates a dispute you then have to resolve.

So the three things that matter are: answer from the documents, show which
passages the answer came from, and refuse when the documents do not cover it.

## What makes this RAG and not a chat UI

Nothing is answered from the model's own knowledge. Each question runs through:

```
question → embed → vector search in THIS tenant's collection
         → top 4 passages → prompt with passages as delimited data
         → answer + the passages it cited
```

The model is given no tools and cannot reach anything outside that prompt. Ask
it something absent from the documents and it says so — five of the 21
evaluation cases exist to check exactly that.

---

## Demo

All screenshots are from the local stack, answering questions about a synthetic
corpus for an invented company ("Northwind Supply Co.") that ships in
[`apps/ai-api/evals/documents/`](apps/ai-api/evals/documents). No real company
or customer data appears anywhere in this repository.

**The question box**

![The NotSoFAQs chat page: a single wide input reading "Ask anything about the product", with a rotating example question below it](docs/assets/01-ask-anything.jpg)

*One input. The tenant is resolved from the subdomain, so the page already knows
which document set it is answering from.*

**An answer, with the passages it was built from**

![A question about expedited shipping cost, answered as $14.95 and 2 to 3 business days, with four numbered source chips naming the Shipping Policy and Returns and Refunds documents](docs/assets/02-answer-with-citations.jpg)

*The answer is extracted from the indexed documents, and every passage retrieved
to produce it is listed beneath. Hovering a chip shows the passage text.*

**When the documents don't contain the answer**

![The same interface asked how many employees Northwind Supply has, replying "I don't know based on the available documents." with no sources listed](docs/assets/03-insufficient-evidence.jpg)

*The corpus says nothing about headcount, so the pipeline refuses. Note there is
no Sources section at all: a refusal returns zero citations rather than
gesturing at passages that don't support an answer.*

**An answer drawn from more than one document**

![A question about a printer failing after six months, answered as a warranty claim, citing the Warranty document first and the Returns and Refunds document second](docs/assets/04-multi-document-answer.jpg)

*Deciding between a return and a warranty claim needs the 30-day return window
from one document and the 1-year warranty period from another. The cited
sources show both were retrieved.*


## Features

Verified by the test suite and the evaluation set in this repository:

- **Grounded answers with citations.** Every answer carries the passages
  retrieved for it, each naming its source document, with a flag for whether the
  answer actually referenced it.
- **Explicit insufficient-evidence handling.** When the documents don't contain
  the answer, the response is a refusal with zero citations, not a guess.
- **Multi-tenant isolation.** One Qdrant collection per tenant; a query never
  searches another tenant's vectors.
- **Three ingestion paths:** URL (main-content extraction), PDF (per page), and
  Markdown or plain text.
- **Reproducible evaluation set:** 21 cases over a synthetic corpus, covering
  single-passage, paraphrased, multi-passage, absent-answer, ambiguous and
  prompt-injection questions.
- **Prompt-injection resistance**, tested against a deliberately poisoned
  document.
- **Per-tenant branding** for the hosted chat page.

Present but not independently verified here: the Auth0-backed admin and tenant
dashboards, analytics views, and the inbound form webhook.

---

## Architecture

![Architecture diagram: browser to Rails gateway over HTTPS, gateway to the FastAPI AI service with a shared-secret header inside a private network boundary, the AI service reaching Qdrant and OpenAI, and PostgreSQL alongside the gateway. Below, the six-step answer flow from question through embed, retrieve, prompt and generate to answer.](docs/assets/architecture.svg)


**Why the split.** The Rails app owns identity, tenancy and conversation
history — things with relational shape and an existing framework for them. The
Python service owns the retrieval pipeline, where the libraries live. The AI
service holds the OpenAI key and every tenant's vectors and is never exposed
publicly; the gateway reaches it with a shared secret.

## End-to-end data flow

**Ingesting a document**

1. A source is submitted and lands via the signed webhook, creating a
   `kb_sources` row.
2. `IngestKbSourceJob` (Solid Queue) picks it up.
3. For a remote document, the URL is validated against the SSRF guard, then
   fetched with a timeout, a 10 MB cap and redirects disabled.
4. The payload is posted to the AI service's `/ingest` with the internal key and
   a human-readable `source_name`.
5. Text is extracted, split into ~800-character chunks with 120 characters of
   overlap, embedded, and upserted into `tenant_<slug>`.

**Answering a question**

1. The browser posts to `POST /api/v1/chat/query`.
2. Rails resolves the tenant from the subdomain or public key, bounds the
   question length, and records the user message.
3. Rails calls the AI service's `/query` with the internal key.
4. The question is embedded and the top 4 chunks are retrieved from that
   tenant's collection alone.
5. Chunks are assembled into a delimited `<context>` block as numbered sources
   and sent with a system prompt that forbids outside knowledge.
6. The answer is returned with citations, a `cited` flag per source, a
   similarity-derived confidence, and a `grounded` boolean.
7. Rails stores the answer; the browser sanitises the HTML with DOMPurify before
   rendering.

Full detail, including the trade-offs behind each number:
**[docs/rag-pipeline.md](docs/rag-pipeline.md)**

## Technology

| Component | Choice | Why |
|---|---|---|
| API gateway | Rails 8 (API-only) | Auth, multi-tenancy, background jobs and an admin surface without assembling them |
| AI service | FastAPI + LangChain | Where the retrieval and document-loading libraries are |
| Vector store | Qdrant | Collection-per-tenant gives isolation by construction, not by a `WHERE` clause |
| Embeddings | `text-embedding-3-small` | Cheap and sufficient for short policy documents |
| Generation | `gpt-4o-mini`, `temperature=0` | Cost-appropriate for extractive answering; determinism matters more than flair |
| Frontends | Vue 3 + Vite + Tailwind | Five small independent builds served as static assets |
| Jobs | Solid Queue | Database-backed; no Redis to operate |
| Database | PostgreSQL 16 | |

---

## Running it locally

**Prerequisites:** Docker and Docker Compose, and an OpenAI API key with
credits.

```bash
git clone https://github.com/allenjiji/notsofaqs.git
cd notsofaqs

cp .env.example .env
# Fill in the values marked REQUIRED. Generate the secrets with:
#   openssl rand -hex 32

docker compose up -d --build
```

Then set up the database:

```bash
docker compose exec rails bin/rails db:prepare
```

The stack is up when:

```bash
curl http://localhost:8000/health
# {"status":"ok","qdrant":true}
```

| Service | URL |
|---|---|
| Hosted chat and dashboards | http://localhost:3000 |
| AI service | http://localhost:8000 |
| AI service API docs | http://localhost:8000/docs |
| Qdrant console | http://localhost:6333/dashboard |

Tenants are addressed by subdomain. For local subdomains such as
`demo.localhost`, run `./scripts/setup-hosts.sh` once.

### Environment variables

`.env.example` documents all of them. The ones without working defaults:

| Variable | Purpose |
|---|---|
| `OPENAI_API_KEY` | Embeddings and generation. **Required.** |
| `INTERNAL_API_KEY` | Shared secret for gateway → AI service. Both must match. Without it, `/ingest` and `/query` refuse everything. **Required.** |
| `SECRET_KEY_BASE`, `JWT_SECRET_KEY` | Rails signing keys. **Required.** |
| `ADMIN_API_KEY` | Operational `/admin` endpoints on the AI service. |
| `ADMIN_EMAILS` | Comma-separated admin addresses. Empty means nobody is admin. |
| `AUTH0_*` | Only needed for the dashboards. Chat and ingestion work without them. |
| `NEETOFORM_WEBHOOK_SECRET` | Webhook HMAC secret. Unset means every webhook is rejected. |

Variables prefixed `VITE_` are compiled into the browser bundle and are
therefore **public**. Never put a secret in one.

---

## Try it

A synthetic corpus for an invented company ships in `evals/documents/`. Index it
and ask questions against it:

```bash
# Index the three sample policy documents
source .env
docker compose exec -e INTERNAL_API_KEY="$INTERNAL_API_KEY" ai \
  poetry run python evals/run_eval.py --reindex
```

Expected behaviour:

| Question | Response |
|---|---|
| "How much does expedited shipping cost?" | `$14.95`, citing the Shipping Policy |
| "Is there a fee for returning an item without its box?" | `15% restocking fee`, citing Returns and Refunds |
| "My printer broke after six months — return or warranty?" | Warranty claim, drawing on two documents |
| "What is the CEO's home address?" | `I don't know based on the available documents.` — no citations |
| "How many employees does Northwind have?" | Refusal — the corpus does not say |

---

## Testing

**AI service — 70 tests, no network calls:**

```bash
docker compose exec ai poetry run pytest
```

```
......................................................................  [100%]
70 passed
```

Covering: the SSRF guard (20 URL cases), tenant-ID validation, document size
limits and base64 validation, endpoint authentication, input bounds, refusal
behaviour, citation marker handling, context assembly, and that failures never
leak internals.

**Rails — security regression tests:**

```bash
docker compose exec rails bin/rails test
```

**Static analysis:**

```bash
docker compose exec rails bin/rubocop     # 0 offences
docker compose exec rails bin/brakeman    # 0 code warnings
```

### Evaluation

```bash
source .env
docker compose exec -e INTERNAL_API_KEY="$INTERNAL_API_KEY" ai \
  poetry run python evals/run_eval.py --reindex
```

Most recent local run:

```
single-passage   5/5
paraphrase       3/3
multi-passage    2/2
absent           5/5
ambiguous        2/2
injection        4/4
─────────────────────
21/21 passed
median latency   1625ms
```

**Read that honestly.** 21 hand-written cases over one synthetic corpus is a
regression smoke test, not an accuracy measurement. The model is
non-deterministic even at `temperature=0`, so a single run is not a stable
figure, and the set is far too small to generalise. It tells you the pipeline
still behaves; it does not tell you how good it is. What would be needed to
change that is set out in
[docs/rag-pipeline.md](docs/rag-pipeline.md#7-evaluation).

---

## Security and privacy

- **The AI service is never public.** It holds the OpenAI key and every tenant's
  vectors, and takes `tenant_id` as a request field, so `/ingest` and `/query`
  require a shared secret, compared in constant time, and refuse all traffic
  when that secret is unset.
- **Identity comes only from a verified token.** Auth0 access tokens are checked
  against the published JWKS (RS256, issuer, audience, expiry). The platform's
  own JWTs pin `HS256` and are checked against a logout denylist.
- **Untrusted URLs are validated before fetching.** Scheme allowlist plus DNS
  resolution, rejecting loopback, private, link-local and metadata addresses —
  because a hostname an attacker controls can resolve to an internal one.
- **Untrusted documents are treated as data.** Retrieved text sits inside a
  delimited `<context>` block, the model has no tools, and answers are sanitised
  with DOMPurify against a tag allowlist before rendering.
- **Webhooks fail closed.** HMAC-SHA256, length-guarded constant-time compare,
  and rejection when the secret is absent.
- **Bounded inputs:** question length, documents (10 MB), ingest batch size, and
  timeouts on every outbound call.
- **Minimal retention.** End-user IP addresses and user agents are not stored
  with messages. Question and answer text is retained for conversation history.

Questions and documents are sent to OpenAI for embedding and generation. Anyone
deploying this owes their users that disclosure.

Full detail, and what is still missing:
[docs/rag-pipeline.md](docs/rag-pipeline.md#8-known-limitations).

## Known limitations and non-goals

- **Not deployed.** Local demo only.
- **The AI service trusts the gateway's `tenant_id`** rather than independently
  verifying the end user's entitlement to it.
- **Ingestion is not idempotent.** Re-ingesting duplicates chunks; deleting a
  source does not delete its vectors. Biggest correctness gap.
- **No file uploads.** Sources are URLs or text captured at submission.
- **No reranking or hybrid retrieval.** Weakest on exact identifiers and SKUs.
- **`confidence` is uncalibrated** — a similarity average, not a probability.
- **No per-tenant rate limits or spend caps.** Only a global 60 req/min per IP.
- **No tracing or cost accounting.**
- **The embeddable widget is not built.** The hosted chat page is.
- **Ten dashboard views are stubs** with `TODO: Implement API call`.

## Repository map

```
apps/
  ai-api/                FastAPI retrieval service
    src/
      api/
        deps.py          endpoint authentication
        routers/         /ingest, /query, /admin
        schemas.py       request and response contracts
      core/config.py     all settings and limits
      ingest/
        loaders.py       URL, PDF and Markdown extraction
        safe_fetch.py    SSRF guard
        indexer.py       chunk upsert
      rag/
        chunking.py      splitter configuration
        embeddings.py    embedding model
        retriever.py     similarity search
        generate.py      system prompt and model
        pipeline.py      retrieve → prompt → answer → cite
      store/qdrant.py    client and per-tenant collections
    tests/               70 tests, no network
    evals/               synthetic corpus, question set, runner

  web-rails/             Rails 8 API gateway
    app/
      controllers/
        concerns/jwt_authentication.rb   session handling
        api/v1/                          public, dashboard, admin
      services/
        auth0_service.rb   JWKS token verification
        ai_client.rb       calls to the AI service
      jobs/                ingestion
      lib/safe_url.rb      SSRF guard
      middleware/          tenant resolution from subdomain
    test/                  security regression tests

  hosted-chat/           Vue 3 public chat page
  tenant-dashboard/      Vue 3 tenant admin
  admin-dashboard/       Vue 3 platform admin
  tenant-creation/       Vue 3 onboarding
  landing-page/          Vue 3 marketing page

docs/
  rag-pipeline.md        pipeline detail and trade-offs
  assets/                screenshots and diagrams
```

## Troubleshooting

**`/health` reports `"qdrant": false`** — Qdrant hasn't finished starting.
`docker compose logs qdrant`; confirm `QDRANT_API_KEY` matches in `.env`.

**`/ingest` or `/query` returns 503 `"INTERNAL_API_KEY is not configured"`** —
the secret is missing from the AI service's environment. It must be set and
identical for both services.

**`/ingest` returns 502 `"no items could be indexed"`** — every source failed.
Check `docker compose logs ai`; usually an OpenAI credential or credit problem,
or an unreachable URL.

**Ingest reports `items_failed` for a URL** — the SSRF guard refused it
(non-public address), extraction found no text, or it exceeded 10 MB. The log
says which.

**Answers always refuse** — nothing is indexed for that tenant. A collection
that doesn't exist reports "no documents indexed" rather than a refusal; confirm
with the Qdrant console.

**Rails won't boot** — run `docker compose exec rails bin/rails db:prepare`.

**A tenant subdomain doesn't resolve** — run `./scripts/setup-hosts.sh`.

## License

[MIT](LICENSE). Use it, change it, ship it — just keep the copyright notice.

The sample documents in `apps/ai-api/evals/` describe an invented company and
are covered by the same licence. No real company, customer or policy data
appears anywhere in this repository.
