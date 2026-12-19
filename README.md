# WebDAV server (WsgiDAV + uv)

A personal WebDAV share, deployed as a [Plume](https://github.com/goyatg/plume)
app behind the platform's nginx and Cloudflare Tunnel.

## App contract

- **Port** — `EXPOSE 8889`, WsgiDAV listens on `0.0.0.0:8889`.
- **Data** — `/data` is the only persistent path; the share is `/data/share`.
- **Config** — env vars set with `plume config:set`:

| Variable | Meaning |
|---|---|
| `WEBDAV_USER` | the one account allowed to read and write the share |
| `WEBDAV_PASSWORD` | its password (digest and basic auth) |

The container renders `/tmp/wsgidav.json` from these at start. Without both
variables it exits before binding, so a misconfigured deploy fails its health
gate instead of serving anonymously.

## Files

- `Dockerfile`, `entrypoint.py`, `healthcheck.py` — the image
- `pyproject.toml`, `uv.lock` — the WsgiDAV dependency
- `share/` — local dev data only (**gitignored**; production data lives in the
  app's `/data` volume)

## Deploy (Plume)

```sh
plume apps:create webdav --from https://github.com/goyatg/webdav.git
plume config:set webdav WEBDAV_USER gourav
plume config:set webdav WEBDAV_PASSWORD        # value on stdin
plume deploy webdav
plume domains:add webdav <host> --public       # WebDAV clients cannot do Cloudflare Access
```

`--public` is required: the app does its own digest auth, and Finder, rclone
and friends cannot complete a Google login.

## Run locally

```sh
docker build -t webdav-dev .
docker run --rm -p 127.0.0.1:8889:8889 \
  -e WEBDAV_USER=gourav -e WEBDAV_PASSWORD=dev \
  -v "$PWD/share:/data/share" webdav-dev
```

`dir_browser` is enabled, so the share is browsable in a browser at
`http://127.0.0.1:8889/` once you sign in.

## Clients

- macOS Finder: Cmd+K → `https://<host>/`
- rclone: `rclone config` → webdav remote → vendor "Other"
- Cyberduck / WinSCP / Windows WebDAV all work (digest auth)

## Security notes

- Digest and basic auth both accepted, digest preferred; TLS terminates at
  Cloudflare, so credentials never cross the wire in clear text.
- The password lives only in the app's env and in the 0600 `/tmp/wsgidav.json`
  rendered at start; rotate with `plume config:set webdav WEBDAV_PASSWORD`.
- The hostname is public (no Cloudflare Access) by necessity; the app's own
  auth is the only gate, so keep the password strong.
