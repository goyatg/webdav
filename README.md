# WebDAV server (WsgiDAV + uv)

WebDAV server bound to `127.0.0.1:8889`, fronted by the VPS nginx (TLS).

## Files

- `wsgidav.yaml` — server config (contains the password; **gitignored**, mounted
  read-only into the container)
- `run.sh` — local dev start script
- `share/` — files served over WebDAV (bind-mounted into the container)
- `Dockerfile`, `compose.yaml`, `.dockerignore` — production container

## Setup

1. Set a real password in `wsgidav.yaml` (replace `CHANGE_ME`). Generate one:
   `openssl rand -base64 24`
2. Add a location block to your nginx server proxying `https://your-domain/dav/`
   to `http://127.0.0.1:8889/` (or your `PORT`; trailing slash strips the
   prefix), then `nginx -t && systemctl reload nginx`

## Run locally

```bash
./run.sh
```

## Deploy

The container listens on `0.0.0.0:$PORT` internally and publishes only
`127.0.0.1:$PORT:$PORT` on the host. `PORT` defaults to `8889`; set it in the
environment or `.env` to change it. `wsgidav.yaml` and `share/` stay on the host
and are bind-mounted; neither is baked into the image. Complete Setup first:
both must exist on the host before the first `docker compose up`.

```bash
docker compose build --pull
docker compose up -d --remove-orphans --wait --wait-timeout 60
```

`dir_browser` is enabled in `wsgidav.yaml`, so the share is browsable in a
browser at `https://your-domain/dav/`.

## Clients

- macOS Finder: Cmd+K → `https://your-domain/dav/`
- rclone: `rclone config` → webdav remote → vendor "Other"
- Cyberduck / WinSCP / Windows WebDAV all work (digest auth)

## Security notes

- The container publishes only on loopback — nothing reachable without passing
  nginx/TLS
- Digest auth: password hash challenge, no cleartext credential on the wire
- `wsgidav.yaml` holds the password — keep it chmod 600 on the VPS, never commit it
- HTTPS via nginx is mandatory (basic-style auth traffic + file contents)
