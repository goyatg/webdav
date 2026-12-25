#!/bin/sh
# Validate the Plume-injected config and start dufs.
#
# dufs serves both WebDAV (PROPFIND, PUT, MKCOL, MOVE, ...) and the browser
# UI with uploads/search from the same root; the single account has full
# read-write access. Digest and basic auth are both offered, digest first.
set -eu

if [ -z "${WEBDAV_USER:-}" ] || [ -z "${WEBDAV_PASSWORD:-}" ]; then
  echo "webdav: WEBDAV_USER and WEBDAV_PASSWORD must be set (plume config:set <app> KEY)" >&2
  exit 1
fi

mkdir -p /data/share

exec dufs /data/share \
  --bind 0.0.0.0 \
  --port 8889 \
  --auth "${WEBDAV_USER}:${WEBDAV_PASSWORD}@/:rw" \
  --allow-all \
  --hidden .DS_Store,._*,Thumbs.db \
  --log-format '$remote_addr "$request" $status'
