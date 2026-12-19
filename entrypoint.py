#!/usr/bin/env python3
"""Render the WsgiDAV config from the environment and start the server.

Plume injects configuration as env vars (`plume config:set`) and keeps /data
as the only persistent path, so the config file and the share are never baked
into the image or mounted from the host.
"""
import json
import os
import sys

CONFIG_PATH = "/tmp/wsgidav.json"
SHARE_ROOT = "/data/share"
PORT = 8889
WSGIDAV = "/app/.venv/bin/wsgidav"


def main() -> None:
    user = os.environ.get("WEBDAV_USER", "").strip()
    password = os.environ.get("WEBDAV_PASSWORD", "")
    if not user or not password:
        sys.exit(
            "webdav: WEBDAV_USER and WEBDAV_PASSWORD must be set "
            "(plume config:set <app> KEY)"
        )

    os.makedirs(SHARE_ROOT, exist_ok=True)

    config = {
        "host": "0.0.0.0",
        "port": PORT,
        "provider_mapping": {"/": SHARE_ROOT},
        "simple_dc": {"user_mapping": {"*": {user: {"password": password}}}},
        "http_authenticator": {
            "accept_basic": True,
            "accept_digest": True,
            "default_to_digest": True,
        },
        "dir_browser": {"enable": True},
        "verbose": 1,
    }
    with open(CONFIG_PATH, "w", encoding="utf-8") as fp:
        json.dump(config, fp)
    os.chmod(CONFIG_PATH, 0o600)

    os.execv(
        WSGIDAV,
        [WSGIDAV, "--config", CONFIG_PATH, "--host", "0.0.0.0", "--port", str(PORT)],
    )


if __name__ == "__main__":
    main()
