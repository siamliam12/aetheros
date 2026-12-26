# Changelog

## v2026.12 — Community Release Preparation

### Added
- **Three ISO editions** via `scripts/build-iso.sh --variant live|install|vmware|all`:
  - `live`: Portable Live USB edition
  - `install`: Primary OS & Dual-Boot Installer edition (`+os-prober`, `grub`, `ntfs-3g`)
  - `vmware`: VMware-optimized edition (`+open-vm-tools`, `gtkmm3`, `xf86-input-vmmouse`, `vmtoolsd` enabled, drops laptop `tlp`/Intel VA-API overrides)
- **Dual-boot mode** in `aether-install` (reuses an existing EFI System Partition without formatting it, preserving Windows Boot Manager)
- **Default browser & web fonts**: `chromium` (Wayland flags preconfigured), `ttf-liberation`, and `libxss`
- **Default pacman mirrorlist** (`etc/pacman.d/mirrorlist`) using GeoIP CDN + US mirrors
- **Friendly `pam_faillock` policy** (`deny = 5`, `unlock_time = 60` seconds)
- **Open-source GitHub scaffolding**: `LICENSE` (MIT), `CONTRIBUTING.md`, validation CI workflow, release ISO build workflow
- **Experimental ARM64 (`aarch64`) scaffold**: `scripts/build-arm.sh` and `docs/ARM64.md`

### Fixed (from real Dell OptiPlex 3040 & QEMU bring-up)
- Removed stale standalone `initrd /.../intel-ucode.img` lines (modern `microcode` hook embeds microcode directly in `initramfs-*.img`)
- Fixed `tuigreet` banner template substitution (`config.toml` added to `build-iso.sh`)
- Masked `systemd-firstboot.service` and linked `/etc/localtime` to skip interactive timezone prompt on live boot
- Centered floating Waybar bottom dock pill to hug icons dynamically; standardized top-bar Nerd Font glyphs and removed network label truncation
- Fixed `aether-install` disk detection for drive `MODEL` names containing spaces (`$NF=="disk"`)
- Added `udevadm settle` + explicit `mount -t btrfs` to avoid stale cached `ext4` mount attempts
- Auto-detected SSD vs HDD (`ROTA`) for Btrfs mount options (`ssd,discard=async` only on SSDs)
- Mounted FAT32 EFI `/boot` *after* copying rootfs to eliminate `cp -a` ownership errors on `vfat`
- Copied kernels directly from `/usr/lib/modules/*/vmlinuz` (works even when `/run/archiso/bootmnt` is unmounted or under `copytoram`)
- Added `pacman-key --populate archlinux` during installation
- Removed `alias grep='rg'` from `.zshrc` so standard `grep -E` works normally
- Updated `scripts/test-qemu.sh` to use `virtio-vga-gl` + `gtk,gl=on` and auto-detect PulseAudio
