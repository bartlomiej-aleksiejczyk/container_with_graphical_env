FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Base packages: Xfce, XRDP, and essentials
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      xfce4 xfce4-terminal \
      xrdp xorgxrdp \
      dbus-x11 dbus \
      sudo locales tzdata \
      ca-certificates curl less nano \
    && rm -rf /var/lib/apt/lists/*

# Locale (adjust if you prefer a different one)
RUN sed -i 's/^# \(en_US.UTF-8 UTF-8\)/\1/' /etc/locale.gen && \
    locale-gen && update-locale LANG=en_US.UTF-8
ENV LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# Copy entrypoint
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

# XRDP default port
EXPOSE 3389

# Keep logs in foreground for easier debugging (optional)
RUN sed -i 's/^#EnableSyslog=true/EnableSyslog=true/' /etc/xrdp/xrdp.ini || true

# Set a sane default command
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
