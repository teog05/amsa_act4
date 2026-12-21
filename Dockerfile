# ---- Etapa 1: instalar dependencias ----
FROM python:3.14-alpine AS builder
COPY --from=ghcr.io/astral-sh/uv:0.9.5 /uv /bin/uv
ENV UV_PYTHON_DOWNLOADS=0 UV_LINK_MODE=copy
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project --no-cache

# ---- Etapa 2: imagen final ----
FROM python:3.14-alpine
COPY --from=ghcr.io/astral-sh/uv:0.9.5 /uv /bin/uv
# UV_NO_SYNC: "uv run" no descarga nada al arrancar
ENV UV_NO_SYNC=1 UV_NO_CACHE=1 UV_PYTHON_DOWNLOADS=0
WORKDIR /app
RUN adduser -D app && chown app /app
COPY --from=builder /app/.venv ./.venv
COPY main.py ./
COPY db ./db
COPY routers ./routers
COPY schemas ./schemas
COPY services ./services
USER app
EXPOSE 8000
CMD ["uv", "run", "fastapi", "run"]
