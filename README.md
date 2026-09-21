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
| `ICECAST_ADMIN_PASSWORD` | icecast web admin |

Listen at **https://$DOMAIN/stream.mp3**. Status page at `https://$DOMAIN/`
(login `admin` / your `ICECAST_ADMIN_PASSWORD`).

## DJ live takeover

Point DJ software (BUTT, Mixxx, OBS…) at the host, port `8005`, mount `/live`,
password `ICECAST_SOURCE_PASSWORD`. The live feed takes priority immediately;
when the DJ disconnects, playback falls back to the music playlist seamlessly.

## Ports

| Port | Purpose |
|---|---|
| 80   | Let's Encrypt challenge, HTTP→HTTPS redirect |
| 443  | Listeners (HTTPS) |
| 8005 | DJ source connection |
| 8000 | Icecast, internal only (via the proxy) |

Change the passwords in `.env` if the defaults are kept; icecast/icecast.xml
and liquidsoap/radio.liq read them from the environment at startup.
