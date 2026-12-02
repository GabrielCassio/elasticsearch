# syntax=docker/dockerfile:1
#------------------------------------------------------------------------------------------------------------------------------
# Dockerfile multi-stage para Python/UV
# Stack utilizada: Python 
#
# Uso:
#   docker build --target dev   -t app:dev   .
#------------------------------------------------------------------------------------------------------------------------------

# ---------- Base ----------
FROM ghcr.io/astral-sh/uv:python3.12-trixie-slim AS base

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

# ---------- Dependencies ----------
FROM base AS dep
ENV PATH="/root/.local/bin/:$PATH"
ENV UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_PYTHON_DOWNLOADS=never
COPY pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-install-project --no-dev

FROM dep AS dep-dev
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-install-project

# ---------- Development ----------
FROM base AS dev
ARG HOST_UID=1000
ARG HOST_GID=1000
RUN groupadd --non-unique --gid ${HOST_GID} dev \
	&& useradd --non-unique --uid ${HOST_UID} --gid ${HOST_GID} --create-home --shell /bin/bash dev
ENV PATH="/app/.venv/bin:$PATH" \	
	UV_LINK_MODE=copy
COPY --from=dep-dev --chown=${HOST_UID}:${HOST_GID} /app/.venv /app/.venv
COPY --chown=${HOST_UID}:${HOST_GID} . .
CMD ["sleep", "infinity"]