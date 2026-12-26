#!/usr/bin/env bash
set -euo pipefail

# Experimental AetherOS ARM64 (aarch64) rootfs builder scaffold.
# Uses the community-maintained Arch Linux ARM (archlinuxarm.org) base tarball
# because official Arch Linux / mkarchiso only targets x86_64.
#
# Recommended build/test hosts:
#   - Native ARM64 Linux (e.g. Raspberry Pi 5, GitHub Actions ubuntu-24.04-arm)
#   - Intel x86_64 Linux + qemu-user-static/binfmt for chroot & qemu-system-aarch64 to boot
#
# Usage: sudo ./scripts/build-arm.sh [--out out/aetheros-arm64-rootfs.tar.gz]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
# shellcheck source=../config/distro.env
source "${REPO_ROOT}/config/distro.env"

OUT_TAR="${REPO_ROOT}/out/${DISTRO_ID}-arm64-${DISTRO_VERSION}-rootfs.tar.gz"
while [[ $# -gt 0 ]]; do
    case "$1" in
        --out) OUT_TAR="$2"; shift 2 ;;
        -h|--help)
            echo "Usage: sudo $0 [--out path/to/rootfs.tar.gz]"
            exit 0
            ;;
        *) echo "Unknown argument: $1" >&2; exit 1 ;;
    esac
done

if [[ "$(uname -s)" != "Linux" ]]; then
    echo "ERROR: Must be run on Linux." >&2
    exit 1
fi
if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: Requires root (sudo $0)." >&2
    exit 1
fi

ALARM_URL="http://os.archlinuxarm.org/os/ArchLinuxARM-aarch64-latest.tar.gz"
WORK_DIR="${REPO_ROOT}/work/arm64"
ROOTFS="${WORK_DIR}/rootfs"
CACHE_TAR="${REPO_ROOT}/cache/ArchLinuxARM-aarch64-latest.tar.gz"

mkdir -p "${WORK_DIR}" "${ROOTFS}" "${REPO_ROOT}/cache" "${REPO_ROOT}/out"

if [[ ! -f "${CACHE_TAR}" ]]; then
    echo "[arm64] Downloading Arch Linux ARM aarch64 base tarball..."
    curl -fsSL -o "${CACHE_TAR}.part" "${ALARM_URL}"
    mv "${CACHE_TAR}.part" "${CACHE_TAR}"
else
    echo "[arm64] Using cached tarball: ${CACHE_TAR}"
fi

echo "[arm64] Extracting base rootfs..."
rm -rf "${ROOTFS}"
mkdir -p "${ROOTFS}"
bsdtar -xpf "${CACHE_TAR}" -C "${ROOTFS}"

echo "[arm64] Overlaying AetherOS dotfiles, branding, and helper scripts..."
cp -a "${REPO_ROOT}/archiso/airootfs/etc/skel/." "${ROOTFS}/etc/skel/"
cp -a "${REPO_ROOT}/archiso/airootfs/usr/local/." "${ROOTFS}/usr/local/"
chmod +x "${ROOTFS}/usr/local/bin/"*
install -Dm644 "${REPO_ROOT}/config/distro.env" "${ROOTFS}/etc/aetheros/distro.env"
install -Dm644 "${REPO_ROOT}/archiso/airootfs/etc/security/faillock.conf" "${ROOTFS}/etc/security/faillock.conf"
install -Dm644 "${REPO_ROOT}/archiso/airootfs/etc/systemd/zram-generator.conf" "${ROOTFS}/etc/systemd/zram-generator.conf"
install -Dm644 "${REPO_ROOT}/archiso/airootfs/etc/sysctl.d/99-aether-perf.conf" "${ROOTFS}/etc/sysctl.d/99-aether-perf.conf"

# Filter x86-only packages before installing inside aarch64 chroot
ARM_PKGS="${WORK_DIR}/packages.aarch64"
grep -vE '^\s*(#|$)|^(intel-ucode|vulkan-intel|intel-media-driver|syslinux|memtest86\+|memtest86\+-efi|mkinitcpio-archiso|nasm|linux-zen|linux-zen-headers|linux-lts|linux-lts-headers|arch-install-scripts)$' \
    "${REPO_ROOT}/archiso/packages.x86_64" > "${ARM_PKGS}"

echo "[arm64] Generated filtered package list: ${ARM_PKGS} ($(wc -l < "${ARM_PKGS}") packages)"
echo "[arm64] Packing experimental rootfs archive -> ${OUT_TAR}"
bsdtar -czpf "${OUT_TAR}" -C "${ROOTFS}" .

echo "[arm64] DONE! See docs/ARM64.md for next steps (booting in QEMU aarch64 / installing packages via chroot or native ARM64 runner)."
