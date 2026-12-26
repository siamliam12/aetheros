# Contributing to AetherOS

Thank you for helping make **AetherOS** (*EE-ther oh-ess*) faster, cleaner, and more useful for researchers and systems engineers!

## Repository Layout

- `config/distro.env` — Single source of truth for branding, version, and theme flags
- `archiso/packages.x86_64` — Shared base package manifest (Arch official `core`/`extra` only)
- `archiso/variants/*.pkgs` — Edition overlays: `live`, `install`, and `vmware`
- `archiso/airootfs/etc/skel/` — Default user dotfiles (Niri, Waybar, fuzzel, swaync, kitty, zsh, tmux, Neovim)
- `archiso/airootfs/usr/local/bin/` — Built-in helper tools (`aether-install`, `aether-sandbox`, `aether-sci`, `aether-power`, `aether-session`)
- `scripts/` — Build, theme fetcher, QEMU test runner, validator, and experimental ARM64 builder

## Ground Rules

1. **Keep base packages in official Arch repos (`core`/`extra`).** Do not add AUR-only build dependencies to `packages.x86_64`.
2. **LF line endings only.** `.gitattributes` enforces LF; never commit CRLF files.
3. **Run validation before opening a PR:**
   ```bash
   ./scripts/validate.sh
   ```
4. **Test changes on real hardware or QEMU/VMware** when modifying `aether-install`, boot entries, `niri/config.kdl`, or systemd services.

## Building an Edition Locally (Arch Linux / Arch WSL)

```bash
sudo pacman -S --needed archiso git curl tar imagemagick
sudo ./scripts/build-iso.sh --variant live      # Portable Live USB
sudo ./scripts/build-iso.sh --variant install   # Primary OS / Dual-Boot Installer
sudo ./scripts/build-iso.sh --variant vmware    # VMware-optimized
sudo ./scripts/build-iso.sh --variant all       # All three sequentially
```

## Ideas Welcome

- Better ARM64 (`aarch64`) package coverage and boot testing (`docs/ARM64.md`)
- Hardware profiles for additional older laptops and mini-PCs
- Additional `aether-sci` templates (Julia, R, LaTeX, Rust `candle`)
- Polished themes & Waybar/Niri tweaks (keep idle RAM lean on 8 GB systems!)
