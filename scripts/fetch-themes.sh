#!/usr/bin/env bash
set -euo pipefail

# Downloads pinned WhiteSur GTK & icon theme tarballs into the staged archiso profile.
# Gracefully falls back to official-repo adw-gtk-theme + papirus-icon-theme if offline or failed.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
# shellcheck source=../config/distro.env
source "${REPO_ROOT}/config/distro.env"

TARGET_AIROOTFS="${1:-}"
if [[ -z "${TARGET_AIROOTFS}" ]]; then
    echo "Usage: $0 <path-to-staged-airootfs>" >&2
    exit 1
fi

if [[ "${FETCH_WHITESUR:-1}" != "1" ]]; then
    echo "[themes] FETCH_WHITESUR=0; keeping official-repo adw-gtk-theme + Papirus fallback."
    exit 0
fi

if ! command -v curl >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1; then
    echo "[themes] WARNING: curl or tar missing; falling back to adw-gtk-theme + Papirus."
    exit 0
fi

CACHE_DIR="${REPO_ROOT}/cache/themes"
THEMES_DST="${TARGET_AIROOTFS}/usr/share/themes"
ICONS_DST="${TARGET_AIROOTFS}/usr/share/icons"
mkdir -p "${CACHE_DIR}" "${THEMES_DST}" "${ICONS_DST}"

set_fallback_gtk() {
    local gtk3="${TARGET_AIROOTFS}/etc/skel/.config/gtk-3.0/settings.ini"
    local gtk4="${TARGET_AIROOTFS}/etc/skel/.config/gtk-4.0/settings.ini"
    for f in "${gtk3}" "${gtk4}"; do
        if [[ -f "${f}" ]]; then
            sed -i 's/^gtk-theme-name=.*/gtk-theme-name=adw-gtk3-dark/' "${f}"
            sed -i 's/^gtk-icon-theme-name=.*/gtk-icon-theme-name=Papirus-Dark/' "${f}"
        fi
    done
    local fuzzel="${TARGET_AIROOTFS}/etc/skel/.config/fuzzel/fuzzel.ini"
    if [[ -f "${fuzzel}" ]]; then
        sed -i 's/^icon-theme=.*/icon-theme=Papirus-Dark/' "${fuzzel}"
    fi
    echo "[themes] Configured fallback GTK theme: adw-gtk3-dark / Papirus-Dark."
}

fetch_and_extract() {
    local url="$1"
    local archive="$2"
    local extract_dir="$3"

    if [[ ! -f "${archive}" ]]; then
        echo "[themes] Downloading ${url} ..."
        if ! curl -fsSL --retry 2 --connect-timeout 15 -o "${archive}.part" "${url}"; then
            rm -f "${archive}.part"
            return 1
        fi
        mv "${archive}.part" "${archive}"
    else
        echo "[themes] Using cached archive ${archive}"
    fi

    rm -rf "${extract_dir}"
    mkdir -p "${extract_dir}"
    tar -xf "${archive}" -C "${extract_dir}" --strip-components=1
}

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

GTK_URL="https://github.com/vinceliuice/WhiteSur-gtk-theme/archive/refs/tags/${WHITESUR_GTK_REF}.tar.gz"
ICON_URL="https://github.com/vinceliuice/WhiteSur-icon-theme/archive/refs/tags/${WHITESUR_ICON_REF}.tar.gz"

OK_GTK=0
OK_ICON=0

if fetch_and_extract "${GTK_URL}" "${CACHE_DIR}/whitesur-gtk-${WHITESUR_GTK_REF}.tar.gz" "${TMP_DIR}/gtk"; then
    if [[ -x "${TMP_DIR}/gtk/install.sh" ]]; then
        echo "[themes] Installing WhiteSur-Dark GTK theme into staged rootfs..."
        if "${TMP_DIR}/gtk/install.sh" -d "${THEMES_DST}" -c Dark -t blue -N stable >/dev/null 2>&1; then
            OK_GTK=1
        fi
    fi
fi

if fetch_and_extract "${ICON_URL}" "${CACHE_DIR}/whitesur-icon-${WHITESUR_ICON_REF}.tar.gz" "${TMP_DIR}/icons"; then
    if [[ -x "${TMP_DIR}/icons/install.sh" ]]; then
        echo "[themes] Installing WhiteSur-dark icon theme into staged rootfs..."
        if "${TMP_DIR}/icons/install.sh" -d "${ICONS_DST}" -t default >/dev/null 2>&1; then
            OK_ICON=1
        fi
    fi
fi

if [[ "${OK_GTK}" -eq 1 && "${OK_ICON}" -eq 1 ]]; then
    echo "[themes] WhiteSur-Dark GTK and icon themes installed successfully."
else
    echo "[themes] WARNING: WhiteSur fetch/install incomplete (gtk=${OK_GTK}, icon=${OK_ICON}). Using fallback."
    set_fallback_gtk
fi
