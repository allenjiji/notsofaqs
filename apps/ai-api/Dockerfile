FROM python:3.11-slim

WORKDIR /app
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8000

RUN pip install --no-cache-dir poetry==2.2.1

# Copy the lockfile too: without it Poetry resolves dependencies afresh on every
# build, so the image contents depend on when it was built.
# Poetry is pinned to the version that generated poetry.lock (lock-version 2.1)
# and must be 2.x: this project declares dependencies in the PEP 621 [project]
# table, which Poetry 1.x does not read.
COPY pyproject.toml poetry.lock /app/
RUN poetry install --no-root --only main

COPY src /app/src

EXPOSE 8000
CMD ["sh", "-c", "poetry run uvicorn src.main:app --host 0.0.0.0 --port ${PORT}"]
