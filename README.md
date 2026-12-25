# WebDAV server (dufs on Plume)

A personal WebDAV share, deployed as a [Plume](https://github.com/goyatg/plume)
app behind the platform's nginx and Cloudflare Tunnel. Served by
[dufs](https://github.com/sigoden/dufs): WebDAV plus a browser UI with
drag-drop upload and search, from one ~10 MB static binary.

## App contract

- **Port** — `EXPOSE 8889`, dufs listens on `0.0.0.0:8889`.
- **Data** — `/data` is the only persistent path; the share is `/data/share`.
- **Config** — env vars set with `plume config:set`:

| Variable | Meaning |
|---|---|
| `WEBDAV_USER` | the one account allowed to read and write the share |
| `WEBDAV_PASSWORD` | its password (digest and basic auth) |

`entrypoint.sh` refuses to start without both variables, so a misconfigured
deploy fails its health gate instead of serving anonymously. Health is dufs's
own `/__dufs__/health` endpoint.

## Files

- `Dockerfile`, `entrypoint.sh` — the image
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

Sign in at `http://127.0.0.1:8889/` in a browser to upload or browse files;
WebDAV clients use the same URL.

## Clients

- Browser: `https://<host>/` — drag-drop upload, search, folder zip download
- macOS Finder: Cmd+K → `https://<host>/`
- rclone: `rclone config` → webdav remote → vendor "Other"
- Cyberduck / WinSCP / Windows WebDAV all work (digest auth)
- KOReader / Kindle WebDAV sync: basic or digest auth, plain WebDAV

## Security notes

- Digest and basic auth are both offered, digest first; TLS terminates at
  Cloudflare, so credentials never cross the wire in clear text.
- The password lives only in the app's env; rotate with
  `plume config:set webdav WEBDAV_PASSWORD`. Digest only works with a
  plaintext password in the auth rule (dufs's hashed passwords are basic-only).
- The hostname is public (no Cloudflare Access) by necessity; the app's own
  auth is the only gate, so keep the password strong.
