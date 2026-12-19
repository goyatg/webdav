# WebDAV (WsgiDAV) on Plume.
#
# App contract: EXPOSE one port and listen on 0.0.0.0; /data is the only
# persistent path; configuration arrives as env vars (WEBDAV_USER,
# WEBDAV_PASSWORD) set with `plume config:set`. Nothing is bind-mounted and
# no secret is baked into an image layer.
FROM python:3.14-slim AS runtime
COPY --from=ghcr.io/astral-sh/uv:0.9 /uv /uvx /usr/local/bin/
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy \
    PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1
WORKDIR /app
COPY pyproject.toml uv.lock ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --frozen --no-dev --no-install-project
COPY entrypoint.py healthcheck.py ./
# uid 1000 matches the deploy user. /data is created and chowned here so Docker
# copies that ownership into the fresh named volume on first mount.
RUN useradd --uid 1000 --create-home appuser \
    && mkdir -p /data/share \
    && chown -R 1000:1000 /data
USER appuser
EXPOSE 8889
HEALTHCHECK --interval=10s --timeout=5s --start-period=5s --retries=3 \
    CMD ["python3", "/app/healthcheck.py"]
ENTRYPOINT ["python3", "/app/entrypoint.py"]
