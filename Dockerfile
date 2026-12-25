# WebDAV on dufs, deployed on Plume.
#
# App contract: EXPOSE one port and listen on 0.0.0.0; /data is the only
# persistent path; configuration arrives as env vars (WEBDAV_USER,
# WEBDAV_PASSWORD) set with `plume config:set`. Nothing is bind-mounted and
# no secret is baked into an image layer.
FROM alpine:3.25

ARG DUFS_VERSION=0.49.0
ARG TARGETARCH

RUN apk add --no-cache ca-certificates \
    && case "${TARGETARCH:-amd64}" in \
         amd64) dufs_arch=x86_64-unknown-linux-musl ;; \
         arm64) dufs_arch=aarch64-unknown-linux-musl ;; \
         arm)   dufs_arch=armv7-unknown-linux-musleabihf ;; \
         *) echo "unsupported TARGETARCH: ${TARGETARCH}" >&2; exit 1 ;; \
       esac \
    && wget -qO- "https://github.com/sigoden/dufs/releases/download/v${DUFS_VERSION}/dufs-v${DUFS_VERSION}-${dufs_arch}.tar.gz" \
       | tar -xz -C /usr/local/bin dufs \
    && chmod 755 /usr/local/bin/dufs \
    && adduser -D -u 1000 -h /home/appuser appuser \
    && mkdir -p /data/share \
    && chown -R 1000:1000 /data

WORKDIR /app
COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

# uid 1000 matches the deploy user, so the fresh named volume keeps the right
# ownership created above.
USER appuser
EXPOSE 8889
HEALTHCHECK --interval=10s --timeout=5s --start-period=5s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8889/__dufs__/health || exit 1
ENTRYPOINT ["/entrypoint.sh"]
