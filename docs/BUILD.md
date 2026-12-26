# Building, Testing, and Flashing AetherOS

## Prerequisites

Build on an **Arch Linux machine or VM** using a native POSIX filesystem (`ext4`, `btrfs`, `xfs`) with at least **15–20 GB free disk space**.

> Do **not** build inside OneDrive, NTFS, or a Windows-mounted WSL2 path (`/mnt/c/...`). Clone the repo into a native Linux directory such as `~/src/linux-distro`.

Install build and test tooling:

```bash
sudo pacman -S --needed archiso qemu-desktop edk2-ovmf git curl tar imagemagick
```

Optional (for stricter lint checks):

```bash
sudo pacman -S --needed shellcheck python
```

## 1. Validate the Repository

```bash
./scripts/validate.sh
```

Checks shell syntax (`bash -n`), `packages.x86_64` duplicates, JSON/JSONC/TOML/INI parsing, and verifies LF line endings across scripts and configs.

## 2. Build the ISO

Standard build (downloads pinned `WhiteSur` GTK & icon themes; falls back automatically to `adw-gtk-theme` + `Papirus-Dark` on failure):

```bash
sudo ./scripts/build-iso.sh
```

Offline build (skips GitHub theme download, uses official-repo `adw-gtk-theme` + `Papirus-Dark`):

```bash
sudo ./scripts/build-iso.sh --offline
```

Output artifacts:
- `out/aetheros-YYYY.MM.DD-x86_64.iso`
- `out/aetheros-YYYY.MM.DD-x86_64.iso.sha256`

To rebuild from a completely clean slate:

```bash
sudo ./scripts/build-iso.sh --clean
```

## 3. Test in QEMU (UEFI + Dual Kernels)

Live boot test:

```bash
./scripts/test-qemu.sh
```

Live credentials:
- User: `researcher` / Password: `aether`
- Root: `root` / Password: `aether`

Full SSD installer test (creates a sparse 32 GB virtual SSD `test-ssd.qcow2`):

```bash
# First boot: run `sudo aether-install` inside the VM
./scripts/test-qemu.sh --disk test-ssd.qcow2

# Second boot: remove ISO and boot the installed SSD directly
./scripts/test-qemu.sh --no-iso --disk test-ssd.qcow2
```

Inside the live or installed VM, verify:
- `uname -r` reports `linux-zen` (or `linux-lts` when selected from the boot menu)
- `swapon --show` shows `/dev/zram0` with `zstd`
- `btrfs subvolume list /` and `sudo snapper list` (after install)
- `clang --version`, `gcc --version`, `rustc --version`, `rizin -v`, `yara -v`, `uv --version`, `pixi --version`
- `aether-sandbox bwrap . ip addr` shows loopback only (no network)

## 4. Flash to a USB Drive

Identify your USB device carefully with `lsblk`, then write the ISO (replace `/dev/sdX` with the **entire USB disk**, not a partition):

```bash
sudo dd bs=4M if=out/aetheros-*.iso of=/dev/sdX conv=fsync status=progress
```

(Alternatively, copy the `.iso` directly onto a Ventoy USB drive.)

## 5. Customizing Packages & Branding

- **Rename / change accent / toggle WhiteSur**: edit [../config/distro.env](../config/distro.env).
- **Add or remove packages**: edit [../archiso/packages.x86_64](../archiso/packages.x86_64) (keep packages in Arch official `core`/`extra` repos).
- **Desktop look & feel**: edit dotfiles under `archiso/airootfs/etc/skel/.config/`.
- **Optional Niri-ordered taskbar**: after installing, if you prefer Niri-strip-ordered taskbar icons instead of `wlr/taskbar`, you can install `niri-taskbar` from AUR and swap it into `~/.config/waybar/config-dock.jsonc`.
