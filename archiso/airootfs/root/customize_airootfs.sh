#!/usr/bin/env bash
set -euo pipefail

# Runs once on live ISO boot (before greetd) via aether-live-init.service.
# Modern archiso deprecated build-time execution of customize_airootfs.sh in favor of
# reproducible builds, so live user creation and locale generation run cleanly here.

DEFAULT_USER="__DEFAULT_USER__"
DISTRO_NAME="__DISTRO_NAME__"
STATE_DIR="/var/lib/aetheros"
MARKER="${STATE_DIR}/.live-initialized"

mkdir -p "${STATE_DIR}"

if [[ ! -f /usr/lib/locale/locale-archive ]] || ! locale -a 2>/dev/null | grep -qi 'en_US.utf8'; then
    echo "[aether-live-init] Generating en_US.UTF-8 locale..."
    locale-gen >/dev/null 2>&1 || true
fi

if id greeter >/dev/null 2>&1; then
    usermod -aG video,input greeter || true
fi

if ! id "${DEFAULT_USER}" >/dev/null 2>&1; then
    useradd -m -G wheel,video,audio,input,kvm,storage -s /usr/bin/zsh "${DEFAULT_USER}"
    echo "${DEFAULT_USER}:aether" | chpasswd
fi

# Refresh skeleton dotfiles only on first boot of live session
cp -rn /etc/skel/. "/home/${DEFAULT_USER}/" 2>/dev/null || true
chown -R "${DEFAULT_USER}:${DEFAULT_USER}" "/home/${DEFAULT_USER}"

echo "root:aether" | chpasswd
chmod 440 /etc/sudoers.d/10-wheel /etc/sudoers.d/99-live-nopasswd 2>/dev/null || true

touch "${MARKER}"
echo "[aether-live-init] ${DISTRO_NAME} live session ready (user: ${DEFAULT_USER})."
