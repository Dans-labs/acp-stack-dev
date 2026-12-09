# Production image for ACP, ACA and MTS.
# Same base as Dockerfile.dev, but the code is baked in (no bind mount) and no watchfiles.
# Build once per project, with that project's folder as the context:
#   docker buildx build --platform linux/amd64 -f Dockerfile -t ekoindarto/acp:0.4.0-amd64 --push ./acp
FROM python:3.12.8-bookworm

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        git curl \
        libpango-1.0-0 libpangoft2-1.0-0 libharfbuzz-subset0 fonts-dejavu-core && \
    rm -rf /var/lib/apt/lists/* && \
    pip install --no-cache-dir uv

RUN useradd -ms /bin/bash app && mkdir -p /opt/venv /app && chown -R app:app /opt/venv /app
USER app
WORKDIR /app

ENV UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:$PATH" \
    PYTHONPATH=/app/src \
    BASE_DIR=/app \
    PYTHONUNBUFFERED=1

# Dependencies first, so this layer is cached when only code changes
COPY --chown=app:app pyproject.toml uv.lock ./
RUN uv sync --frozen --no-install-project

# Then the code (see .dockerignore: no secrets, data or logs end up in the image)
COPY --chown=app:app . .

CMD ["python", "-m", "src.main"]