# Building & Testing AetherOS on ARM64 (`aarch64`)

## The Honest Status of Arch on ARM

Official Arch Linux (and `mkarchiso`) only supports **x86_64**. However, a separate community-maintained project — **[Arch Linux ARM](https://archlinuxarm.org/)** (`archlinuxarm.org`) — provides an active `aarch64` base and package ecosystem.

That means **you do NOT need to build an entire distro from scratch** to start supporting ARM64! You can layer AetherOS's dotfiles, helpers, Wayland desktop, and toolchain on top of Arch Linux ARM using the experimental scaffold at [../scripts/build-arm.sh](../scripts/build-arm.sh).

### Differences to Expect on ARM64
- **x86-only packages excluded**: `intel-ucode`, `vulkan-intel`, `intel-media-driver`, `syslinux`, `memtest86+`, `nasm`, `linux-zen`/`linux-lts` (ARM uses `linux-aarch64` or board-specific kernels like `linux-rpi`).
- **Package lag/gaps**: Some packages (like `niri`, `pixi`, or `awww`) may lag upstream Arch x86_64 or need compiling via `makepkg` / community binary repos.
- **Bootloaders**: UEFI `systemd-boot` or GRUB for generic ARM64 (`virt`, Apple Silicon VMs, Snapdragon laptops); U-Boot for SBCs like Raspberry Pi.

---

## How to Test ARM64 When You Only Own Intel Hardware

### Option 1: QEMU Full-System Emulation (on your Intel Linux machine / WSL)
Install ARM64 emulation and UEFI firmware:

```bash
# Arch Linux
sudo pacman -S --needed qemu-system-aarch64 edk2-aarch64 libarchive

# Ubuntu / Debian
sudo apt install qemu-system-arm qemu-efi-aarch64 libarchive-tools
```

Run a generic ARM64 VM (slow TCG software emulation, real ARM64 instructions):

```bash
qemu-system-aarch64 \
  -M virt -cpu cortex-a72 -m 4G -smp 4 \
  -bios /usr/share/edk2/aarch64/QEMU_EFI.fd \
  -device virtio-gpu-pci -device virtio-keyboard-pci -device virtio-mouse-pci \
  -drive file=aetheros-arm64.img,format=raw,if=virtio \
  -nic user,model=virtio-net-pci \
  -serial stdio
```

### Option 2: Free Native ARM64 Hardware on GitHub Actions (Recommended!)
Public GitHub repositories get **free native `ubuntu-24.04-arm` runners**. Once AetherOS is pushed to GitHub as open source, you can add a workflow job with `runs-on: ubuntu-24.04-arm` to build and smoke-test AetherOS `aarch64` at **full native speed** without owning any ARM hardware!

## Running the Experimental Scaffold

```bash
sudo ./scripts/build-arm.sh
```

This downloads the Arch Linux ARM `aarch64` base tarball, overlays AetherOS's dotfiles, branding, `faillock`, `zram`, `sysctl`, and helper scripts, generates a filtered `work/arm64/packages.aarch64` manifest, and writes `out/aetheros-arm64-*.tar.gz`.
