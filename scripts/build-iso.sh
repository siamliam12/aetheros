#!/usr/bin/env bash
set -euo pipefail

# Build AetherOS bootable ISO(s) using mkarchiso on a native Linux filesystem.
# Usage: sudo ./scripts/build-iso.sh [--variant live|install|vmware|all] [--offline] [--clean]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
# shellcheck source=../config/distro.env
source "${REPO_ROOT}/config/distro.env"

OFFLINE=0
CLEAN=0
VARIANT="live"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --variant)
            VARIANT="${2:-}"
            shift 2
            ;;
        --offline) OFFLINE=1; shift ;;
        --clean)   CLEAN=1; shift ;;
        -h|--help)
            echo "Usage: sudo $0 [--variant live|install|vmware|all] [--offline] [--clean]"
            echo ""
            echo "Variants:"
            echo "  live     Portable Live USB edition (default)"
            echo "  install  Primary OS / Dual-Boot Installer edition (+os-prober, grub, ntfs-3g)"
            echo "  vmware   VMware-optimized edition (+open-vm-tools, gtkmm3, vmtoolsd enabled)"
            echo "  all      Build all three editions sequentially"
            exit 0
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

case "${VARIANT}" in
    live|install|vmware|all) ;;
    *)
        echo "ERROR: Invalid variant '${VARIANT}'. Choose: live, install, vmware, or all." >&2
        exit 1
        ;;
esac

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "ERROR: build-iso.sh must be run on Linux (found $(uname -s))." >&2
    exit 1
fi

if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: mkarchiso requires root. Re-run with: sudo $0 $*" >&2
    exit 1
fi

if ! command -v mkarchiso >/dev/null 2>&1; then
    echo "ERROR: mkarchiso not found. Install it with: pacman -S archiso" >&2
    exit 1
fi

# Reject non-POSIX filesystems (NTFS / OneDrive / DrvFs / FUSE)
FS_TYPE="$(stat -f -c '%T' "${REPO_ROOT}" 2>/dev/null || echo unknown)"
case "${FS_TYPE}" in
    fuse*|ntfs*|vfat|msdos|cifs|smb*|9p)
        echo "ERROR: ${REPO_ROOT} is on filesystem '${FS_TYPE}'." >&2
        echo "       Building archiso on non-POSIX/synced filesystems breaks permissions and symlinks." >&2
        echo "       Clone this repo onto a native ext4/btrfs/xfs directory before building." >&2
        exit 1
        ;;
esac

AVAIL_KB="$(df -Pk "${REPO_ROOT}" | awk 'NR==2 {print $4}')"
if [[ "${AVAIL_KB}" -lt 15728640 ]]; then
    echo "WARNING: Less than 15 GiB free on ${REPO_ROOT} ($((AVAIL_KB / 1048576)) GiB available)." >&2
fi

WORK_ROOT="${REPO_ROOT}/work"
OUT_DIR="${REPO_ROOT}/out"
mkdir -p "${WORK_ROOT}" "${OUT_DIR}"

if [[ "${CLEAN}" -eq 1 ]]; then
    echo "[build] Cleaning previous work/ directory..."
    rm -rf "${WORK_ROOT}"
    mkdir -p "${WORK_ROOT}"
fi

template_file() {
    local file="$1"
    local iso_name="$2"
    local variant_label="$3"
    [[ -f "${file}" ]] || return 0
    sed -i \
        -e "s|__DISTRO_NAME__|${DISTRO_NAME}|g" \
        -e "s|__DISTRO_ID__|${DISTRO_ID}|g" \
        -e "s|__DISTRO_VARIANT__|${variant_label}|g" \
        -e "s|__ISO_NAME__|${iso_name}|g" \
        -e "s|__DISTRO_VERSION__|${DISTRO_VERSION}|g" \
        -e "s|__DISTRO_TAGLINE__|${DISTRO_TAGLINE}|g" \
        -e "s|__DISTRO_HOME_URL__|${DISTRO_HOME_URL}|g" \
        -e "s|__ISO_LABEL__|${ISO_LABEL}|g" \
        -e "s|__ISO_PUBLISHER__|${ISO_PUBLISHER}|g" \
        -e "s|__DEFAULT_USER__|${DEFAULT_USER}|g" \
        -e "s|__HOSTNAME_DEFAULT__|${HOSTNAME_DEFAULT}|g" \
        -e "s|__ACCENT_HEX__|${ACCENT_HEX}|g" \
        "${file}"
}

build_one() {
    local v="$1"
    local staged_profile="${WORK_ROOT}/profile-${v}"
    local build_work="${WORK_ROOT}/build-${v}"
    local iso_name="${DISTRO_ID}-${v}"
    local variant_title="${v^}"

    rm -rf "${staged_profile}" "${build_work}"
    mkdir -p "${staged_profile}"

    echo "================================================================"
    echo "[build] Staging ${DISTRO_NAME} ${DISTRO_VERSION} — variant: ${v}"
    echo "================================================================"
    cp -a "${REPO_ROOT}/archiso/." "${staged_profile}/"

    # Append variant-specific package overlay (never leave variants/ dir inside staged profile root confusion)
    if [[ -f "${REPO_ROOT}/archiso/variants/${v}.pkgs" ]]; then
        echo "" >> "${staged_profile}/packages.x86_64"
        echo "# --- Variant overlay: ${v} ---" >> "${staged_profile}/packages.x86_64"
        grep -vE '^\s*(#|$)' "${REPO_ROOT}/archiso/variants/${v}.pkgs" >> "${staged_profile}/packages.x86_64" || true
    fi
    rm -rf "${staged_profile}/variants"

    # Ensure profiledef.sh uses the variant-specific ISO name
    sed -i "s|^iso_name=.*|iso_name=\"${iso_name}\"|" "${staged_profile}/profiledef.sh"

    while IFS= read -r -d '' f; do
        template_file "${f}" "${iso_name}" "${variant_title}"
    done < <(find "${staged_profile}" -type f \( \
        -name 'profiledef.sh' -o \
        -name 'os-release' -o \
        -name 'hostname' -o \
        -name 'config.toml' -o \
        -name '*.conf' -o \
        -name '*.cfg' -o \
        -name 'customize_airootfs.sh' -o \
        -name 'aether-*' \
        \) -print0)

    # Record variant metadata inside rootfs
    install -Dm644 "${REPO_ROOT}/config/distro.env" "${staged_profile}/airootfs/etc/aetheros/distro.env"
    echo "AETHER_VARIANT=${v}" >> "${staged_profile}/airootfs/etc/aetheros/distro.env"

    # Guarantee executable bits regardless of source checkout umask
    chmod +x "${staged_profile}/airootfs/root/customize_airootfs.sh"
    chmod +x "${staged_profile}/airootfs/usr/local/bin/"*

    # Declaratively enable systemd services via symlinks in the staged profile
    # (done here instead of git so Windows/OneDrive checkouts never drop symlinks)
    local sys_etc="${staged_profile}/airootfs/etc/systemd/system"
    mkdir -p "${sys_etc}/multi-user.target.wants" \
             "${sys_etc}/timers.target.wants" \
             "${sys_etc}/graphical.target.wants"

    ln -sf /usr/lib/systemd/system/NetworkManager.service "${sys_etc}/multi-user.target.wants/NetworkManager.service"
    ln -sf /usr/lib/systemd/system/bluetooth.service "${sys_etc}/multi-user.target.wants/bluetooth.service"
    ln -sf /usr/lib/systemd/system/acpid.service "${sys_etc}/multi-user.target.wants/acpid.service"
    ln -sf /usr/lib/systemd/system/systemd-timesyncd.service "${sys_etc}/multi-user.target.wants/systemd-timesyncd.service"
    ln -sf /etc/systemd/system/aether-live-init.service "${sys_etc}/multi-user.target.wants/aether-live-init.service"
    ln -sf /usr/lib/systemd/system/fstrim.timer "${sys_etc}/timers.target.wants/fstrim.timer"
    ln -sf /usr/lib/systemd/system/greetd.service "${sys_etc}/display-manager.service"
    ln -sf /usr/lib/systemd/system/graphical.target "${sys_etc}/default.target"

    if [[ "${v}" == "vmware" ]]; then
        # VMware optimization: enable VMware tools & drop laptop TLP / Intel VA-API override
        ln -sf /usr/lib/systemd/system/vmtoolsd.service "${sys_etc}/multi-user.target.wants/vmtoolsd.service"
        ln -sf /usr/lib/systemd/system/vmware-vmblock-fuse.service "${sys_etc}/multi-user.target.wants/vmware-vmblock-fuse.service"
        sed -i '/^LIBVA_DRIVER_NAME=/d' "${staged_profile}/airootfs/etc/skel/.config/environment.d/10-wayland.conf"
        sed -i '/^export LIBVA_DRIVER_NAME=/d' "${staged_profile}/airootfs/usr/local/bin/aether-session"
        echo "WLR_NO_HARDWARE_CURSORS=1" >> "${staged_profile}/airootfs/etc/skel/.config/environment.d/10-wayland.conf"
    else
        ln -sf /usr/lib/systemd/system/tlp.service "${sys_etc}/multi-user.target.wants/tlp.service"
    fi

    # Skip interactive systemd-firstboot prompt on live boot
    ln -sf /usr/share/zoneinfo/UTC "${staged_profile}/airootfs/etc/localtime"
    ln -sf /dev/null "${sys_etc}/systemd-firstboot.service"

    # Generate crisp dark slate gradient PNG wallpaper if ImageMagick is present
    local wall_dir="${staged_profile}/airootfs/usr/local/share/aetheros/wallpapers"
    mkdir -p "${wall_dir}"
    if command -v magick >/dev/null 2>&1; then
        echo "[build] Generating default dark slate wallpaper via ImageMagick..."
        magick -size 1920x1080 radial-gradient:"#202a3d-#10131b" \
            \( -size 1920x1080 plasma:none -blur 0x60 -colorspace Gray -alpha set -channel A -evaluate multiply 0.08 \) \
            -compose Overlay -composite \
            "${wall_dir}/aether-slate.png"
    fi

    # Fetch WhiteSur GTK/icon themes (or gracefully fall back to adw-gtk-theme + Papirus)
    if [[ "${OFFLINE}" -eq 0 ]]; then
        bash "${SCRIPT_DIR}/fetch-themes.sh" "${staged_profile}/airootfs"
    else
        echo "[build] --offline set: using official-repo adw-gtk-theme + Papirus."
        FETCH_WHITESUR=0 bash "${SCRIPT_DIR}/fetch-themes.sh" "${staged_profile}/airootfs"
    fi

    echo "[build] Running mkarchiso for variant '${v}'..."
    mkarchiso -v -w "${build_work}" -o "${OUT_DIR}" "${staged_profile}"

    local iso_file
    iso_file="$(ls -1t "${OUT_DIR}"/${iso_name}-*.iso 2>/dev/null | head -n1 || true)"
    if [[ -n "${iso_file}" ]]; then
        (cd "${OUT_DIR}" && sha256sum "$(basename "${iso_file}")" > "$(basename "${iso_file}").sha256")
        echo "[build] DONE (${v})!"
        echo "[build] ISO:    ${iso_file}"
        echo "[build] SHA256: ${iso_file}.sha256"
        ls -lh "${iso_file}"
    else
        echo "ERROR: mkarchiso finished but no ISO matching ${OUT_DIR}/${iso_name}-*.iso was found." >&2
        exit 1
    fi
}

if [[ "${VARIANT}" == "all" ]]; then
    for v in live install vmware; do
        build_one "${v}"
    done
else
    build_one "${VARIANT}"
fi
