# Cyberdelia Radio

Internet radio station: Liquidsoap plays the MP3s in `music/` (or live audio
from a DJ), streams to Icecast, and Caddy serves it all over HTTPS with an
automatically issued and renewed Let's Encrypt certificate.

```
docker-compose.yml        the three services
.env.example              DOMAIN setting for Let's Encrypt
caddy/Caddyfile           HTTPS termination
icecast/icecast.xml       Icecast server config
liquidsoap/radio.liq      playout: DJ input with music fallback
music/                    put your .mp3 files here
```

## Run

```sh
cp .env.example .env   # then set DOMAIN and the passwords
docker compose up -d
```

Credentials live in `.env` only (never committed):

| Variable | Purpose |
|---|---|
| `DOMAIN` | public DNS name, used by Caddy for Let's Encrypt |
| `ICECAST_SOURCE_PASSWORD` | source password (liquidsoap → icecast, and DJ → liquidsoap) |
| `ICECAST_ADMIN_PASSWORD` | Icecast web admin |
| `ICECAST_RELAY_PASSWORD` | Icecast relays (set even if relays are unused) |

Listen at **https://$DOMAIN/stream.mp3**. Only this stream is public; all other
HTTP paths return an empty 404 response.

For administration, create an SSH tunnel to the server's loopback-only Icecast
port, then open `http://localhost:8000/admin/` (login `admin` / your
`ICECAST_ADMIN_PASSWORD`):

```sh
ssh -L 8000:127.0.0.1:8000 user@$DOMAIN
```

## DJ live takeover

Point DJ software (BUTT, Mixxx, OBS…) at the host, port `8005`, mount `/live`,
password `ICECAST_SOURCE_PASSWORD`. The live feed takes priority immediately;
when the DJ disconnects, playback falls back to the music playlist seamlessly.

## Ports

| Port | Purpose |
|---|---|
| 80   | Let's Encrypt challenge, HTTP→HTTPS redirect |
| 443  | Listeners (HTTPS) |
| 8005 | DJ source connection (via the proxy) |
| 8000 | Icecast administration, server loopback only |

Change every password in `.env`; `icecast/icecast.xml` and
`liquidsoap/radio.liq` read them from the environment at startup. Use a
separate random value for each credential and run `chmod 600 .env`.

## Hardening

Caddy exposes only `GET /stream.mp3` and the DJ source mount. It returns generic
404 responses for status, version, admin, and probe requests; removes `Server`,
`Via`, and `X-Powered-By` headers; and disables HTTP/3. Liquidsoap is not directly
published on the host. Containers have read-only root filesystems, dropped Linux
capabilities, no-new-privileges, PID limits, and temporary in-memory `/tmp`.
Icecast administration is bound to `127.0.0.1` only.

These measures reduce version disclosure but cannot prevent all fingerprinting:
TLS handshakes, timing, and protocol behavior can still reveal implementation
families. Restrict port 8005 to trusted DJ IP addresses with the host firewall
when possible, and keep SSH restricted separately. DJ sources use plaintext HTTP
on port 8005, so use a trusted network/VPN if credentials must be protected in
transit.
