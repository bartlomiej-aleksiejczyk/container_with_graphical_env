#!/usr/bin/env bash
set -euo pipefail

# --- Config from environment ---
USERNAME="${USERNAME:-appuser}"
PASSWORD="${PASSWORD:-ChangeMe123}"
USER_UID="${UID:-1000}"
USER_GID="${GID:-1000}"
TZ="${TZ:-UTC}"

# --- Timezone ---
ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime || true
echo "$TZ" > /etc/timezone || true

# --- Create group/user if missing (idempotent) ---
if ! getent group "${USER_GID}" >/dev/null 2>&1; then
  groupadd -g "${USER_GID}" "${USERNAME}" || true
fi

if ! id -u "${USERNAME}" >/dev/null 2>&1; then
  useradd -m -s /bin/bash -u "${USER_UID}" -g "${USER_GID}" "${USERNAME}"
fi

# Set password each start (use secrets for production)
echo "${USERNAME}:${PASSWORD}" | chpasswd
usermod -aG sudo "${USERNAME}" || true

# Ensure home exists and has an Xfce session by default
USER_HOME="$(getent passwd "${USERNAME}" | cut -d: -f6)"
mkdir -p "${USER_HOME}"
chown -R "${USERNAME}:${USER_GID}" "${USER_HOME}"

# Tell XRDP to start Xfce for this user (works with xorgxrdp)
if [[ ! -f "${USER_HOME}/.xsession" ]]; then
  echo "startxfce4" > "${USER_HOME}/.xsession"
  chown "${USERNAME}:${USER_GID}" "${USER_HOME}/.xsession"
fi

# Some distros need this to avoid Polkit/consolekit prompts
mkdir -p /var/run/dbus
dbus-daemon --system --fork || true

# xrdp wants the color scheme file owned by xrdp user
adduser xrdp ssl-cert || true
chown xrdp:xrdp /var/run/xrdp || true 2>/dev/null || true

# Start XRDP services (sesman first)
echo "[entrypoint] starting xrdp-sesman..."
/usr/sbin/xrdp-sesman --nodaemon &
sleep 1

echo "[entrypoint] starting xrdp on :3389..."
exec /usr/sbin/xrdp --nodaemon
