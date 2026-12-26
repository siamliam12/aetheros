#!/usr/bin/env bash
set -euo pipefail

# Boot the built AetherOS ISO in QEMU with UEFI (OVMF) and optional virtual SSD to test installs.
# Usage: ./scripts/test-qemu.sh [path/to.iso] [--disk test.qcow2] [--ram 4G] [--cpus 4] [--no-iso]

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
# shellcheck source=../config/distro.env
source "${REPO_ROOT}/config/distro.env"

ISO_PATH=""
DISK_PATH=""
RAM="4G"
CPUS="4"
BOOT_ISO=1

while [[ $# -gt 0 ]]; do
    case "$1" in
        --disk)   DISK_PATH="$2"; shift 2 ;;
        --ram)    RAM="$2"; shift 2 ;;
        --cpus)   CPUS="$2"; shift 2 ;;
        --no-iso) BOOT_ISO=0; shift ;;
        -h|--help)
            echo "Usage: $0 [path/to.iso] [--disk test.qcow2] [--ram 4G] [--cpus 4] [--no-iso]"
            exit 0
            ;;
        *)
            ISO_PATH="$1"; shift ;;
    esac
done

if ! command -v qemu-system-x86_64 >/dev/null 2>&1; then
    echo "ERROR: qemu-system-x86_64 not found. Install qemu-desktop (or qemu-system-x86)." >&2
    exit 1
fi

if [[ "${BOOT_ISO}" -eq 1 && -z "${ISO_PATH}" ]]; then
    ISO_PATH="$(ls -1t "${REPO_ROOT}/out"/${DISTRO_ID}-*.iso 2>/dev/null | head -n1 || true)"
    if [[ -z "${ISO_PATH}" ]]; then
        echo "ERROR: No ISO found in ${REPO_ROOT}/out/. Build one with scripts/build-iso.sh first." >&2
        exit 1
    fi
fi

# Locate OVMF UEFI firmware across common Linux distro paths
OVMF_CODE=""
OVMF_VARS_SRC=""
for pair in \
    "/usr/share/edk2/x64/OVMF_CODE.4m.fd:/usr/share/edk2/x64/OVMF_VARS.4m.fd" \
    "/usr/share/edk2-ovmf/x64/OVMF_CODE.4m.fd:/usr/share/edk2-ovmf/x64/OVMF_VARS.4m.fd" \
    "/usr/share/edk2-ovmf/x64/OVMF_CODE.fd:/usr/share/edk2-ovmf/x64/OVMF_VARS.fd" \
    "/usr/share/OVMF/OVMF_CODE_4M.fd:/usr/share/OVMF/OVMF_VARS_4M.fd" \
    "/usr/share/OVMF/OVMF_CODE.fd:/usr/share/OVMF/OVMF_VARS.fd"; do
    c="${pair%%:*}"
    v="${pair##*:}"
    if [[ -f "${c}" && -f "${v}" ]]; then
        OVMF_CODE="${c}"
        OVMF_VARS_SRC="${v}"
        break
    fi
done

if [[ -z "${OVMF_CODE}" ]]; then
    echo "ERROR: OVMF UEFI firmware not found. Install edk2-ovmf (Arch) or ovmf (Debian/Ubuntu)." >&2
    exit 1
fi

OVMF_VARS_TMP="$(mktemp --suffix=.fd)"
cp "${OVMF_VARS_SRC}" "${OVMF_VARS_TMP}"
trap 'rm -f "${OVMF_VARS_TMP}"' EXIT

QEMU_ARGS=(
    -machine q35,smm=on
    -m "${RAM}"
    -smp "${CPUS}"
    -drive "if=pflash,format=raw,readonly=on,file=${OVMF_CODE}"
    -drive "if=pflash,format=raw,file=${OVMF_VARS_TMP}"
    -device virtio-vga-gl
    -display gtk,gl=on
    -usb -device usb-tablet
    -nic user,model=virtio-net-pci
)

# Attach PulseAudio only if a socket/server is reachable; otherwise disable audio cleanly
if [[ -n "${PULSE_SERVER:-}" || -S "${XDG_RUNTIME_DIR:-/run/user/0}/pulse/native" || -S /mnt/wslg/PulseServer ]]; then
    QEMU_ARGS+=(-audiodev pa,id=snd0 -device intel-hda -device hda-duplex,audiodev=snd0)
else
    QEMU_ARGS+=(-audiodev none,id=snd0)
fi

if [[ -r /dev/kvm && -w /dev/kvm ]]; then
    QEMU_ARGS+=(-enable-kvm -cpu host)
    echo "[qemu] KVM acceleration enabled."
else
    QEMU_ARGS+=(-cpu max)
    echo "[qemu] WARNING: /dev/kvm unavailable; falling back to TCG software emulation (slow)."
fi

if [[ "${BOOT_ISO}" -eq 1 ]]; then
    QEMU_ARGS+=(-cdrom "${ISO_PATH}" -boot order=d)
    echo "[qemu] Booting ISO: ${ISO_PATH}"
fi

if [[ -n "${DISK_PATH}" ]]; then
    if [[ ! -f "${DISK_PATH}" ]]; then
        echo "[qemu] Creating 32G virtual SSD image at ${DISK_PATH}..."
        qemu-img create -f qcow2 "${DISK_PATH}" 32G
    fi
    QEMU_ARGS+=(-drive "file=${DISK_PATH},format=qcow2,if=virtio,discard=unmap")
    echo "[qemu] Attached virtual SSD: ${DISK_PATH}"
fi

exec qemu-system-x86_64 "${QEMU_ARGS[@]}"
