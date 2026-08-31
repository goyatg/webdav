# WebDAV server (WsgiDAV + uv)

WebDAV server bound to `127.0.0.1:8080`, fronted by your existing nginx (TLS).

## Files
- `wsgidav.yaml` — server config (contains the password; **gitignored**)
- `run.sh` — start script
- `share/` — files served over WebDAV

## Setup
1. Set a real password in `wsgidav.yaml` (replace `CHANGE_ME`). Generate one:
   `openssl rand -base64 24`
2. Add a location block to your nginx server block proxying to
   `http://127.0.0.1:8080/` (trailing slash strips any prefix), then
   `nginx -t && systemctl reload nginx`
3. Run: `./run.sh`

## Deploy to VPS
```bash
rsync -a --exclude .pi --exclude .git --exclude share ./ vps:/opt/webdav/
ssh vps
cd /opt/webdav
uv sync        # needs uv installed on the VPS
./run.sh
```
Run it under whatever persistence you prefer (systemd, tmux, etc.).

## Clients
- macOS Finder: Cmd+K → `https://your-domain/dav/`
- rclone: `rclone config` → webdav remote → vendor "Other"
- Cyberduck / WinSCP / Windows WebDAV all work (digest auth)

## Security notes
- Server listens on localhost only — nothing reachable without passing nginx/TLS
- Digest auth: password hash challenge, no cleartext credential on the wire
- `wsgidav.yaml` holds the password — keep it chmod 600 on the VPS, never commit it
- HTTPS via nginx is mandatory (basic-style auth traffic + file contents)
