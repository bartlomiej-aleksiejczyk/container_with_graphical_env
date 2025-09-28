# Xfce + XRDP in Docker

Lightweight **Xfce desktop** over **RDP** (port **3389**) with a persistent home.

## Quick start

```bash
docker compose up -d --build
# optional: sudo ufw allow 3389/tcp
```

Connect via RDP to `SERVER_IP:3389`.
Default creds (change them): `appuser` / `ChangeMe123`.

## Install apps in container

```bash
docker exec -it xfce-rdp bash
apt-get update && apt-get install -y firefox
```

**Config:** edit env vars in `docker-compose.yml` (`USERNAME`, `PASSWORD`, `UID`, `GID`, `TZ`).
**Security:** don’t expose 3389 publicly; use firewall/tunneling and avoid hardcoding real passwords.
