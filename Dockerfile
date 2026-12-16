# --- Runtime image (uv + WsgiDAV) ---
FROM python:3.14-slim AS runtime
COPY --from=ghcr.io/astral-sh/uv:0.9 /uv /uvx /usr/local/bin/
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy \
    PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-dev --no-install-project
# wsgidav.yaml holds the password and share/ holds the files: neither is baked
# into the image, both are bind-mounted at runtime. uid 1000 matches the deploy
# user on the VPS so share/ is readable/writable.
RUN useradd --uid 1000 --create-home appuser
USER appuser
# Default listen port; override with the PORT environment variable at runtime.
ENV PORT=8889
EXPOSE 8889
# The config file binds 127.0.0.1 for host-only dev; inside a container it must
# listen on all interfaces for the loopback-only published port to reach it.
CMD ["sh", "-c", "exec /app/.venv/bin/wsgidav -c /app/wsgidav.yaml --host 0.0.0.0 --port \"${PORT:-8889}\""]
