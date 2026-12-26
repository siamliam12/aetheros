# AetherOS

> **Pronounced:** ***EE-ther oh-ess*** (`/ˈiːθər oʊˈɛs/`, rhymes with *"either"* / *"ether"*)
>
> **Research · Systems · Craft**

A lightweight, Arch-based (`archiso`) Linux distribution crafted for researchers, systems programmers, compiler and kernel hackers, data scientists, and reverse engineers — built to fly even on older Core i3 / 8 GB RAM laptops with a sleek dark macOS-inspired scrollable Wayland desktop.

## Editions (3 ISO Variants)

| Edition | Build Flag | Best For | Key Differences |
|---|---|---|---|
| **Live USB** | `--variant live` | Try AetherOS safely without touching any drive, rescue USB, portable research stick | Lean base + full tooling + `copytoram` option |
| **Install / Dual-Boot** | `--variant install` | Primary OS or dual-boot alongside Windows on SSD/HDD | Adds `os-prober`, `grub`, `ntfs-3g` + interactive dual-boot mode in `aether-install` |
| **VMware** | `--variant vmware` | Running smoothly inside VMware Workstation / Player / Fusion | Adds `open-vm-tools`, `gtkmm3`, `xf86-input-vmmouse`, enables `vmtoolsd`, drops laptop `tlp` / Intel VA-API overrides |

*(Note: `aether-install` is also included on all editions so you can install right after trying the Live USB!)*

## Highlights

- **Desktop & Feel**: **Niri** scrollable Wayland compositor with smooth horizontal sliding animations, frosted dark slate/ice-blue aesthetic (`Inter` + `JetBrains Mono Nerd Font`), top menu bar (`waybar`), centered icon-hugging floating dock (`waybar` + `wlr/taskbar`), Spotlight-style launcher (`fuzzel`), control center (`swaync`), **`chromium`** preconfigured for native Wayland, and `greetd` + `tuigreet` login.
- **Kernels & Memory**: Dual kernels — **`linux-zen`** (default for snappy desktop latency) + **`linux-lts`** (fallback & reference kernel) with matching headers, plus **`zram` (`zstd`, 100% RAM cap)** tuned for 8 GB RAM.
- **Storage & Safety**: **`aether-install`** `gum` TUI installer supporting **Full Disk** and **Dual-Boot (preserves Windows EFI)**, **Btrfs + `zstd` compression** (SSD/HDD auto-detected), subvolumes (`@`, `@home`, `@log`, `@pkg`, `@snapshots`), **Snapper / `snap-pac`** auto-snapshots, and **optional LUKS2 full-disk encryption**.
- **Systems / Kernel / Compiler Dev**: `gcc`, `clang`/`llvm`/`lld`, `lldb`, `cmake`, `ninja`, `meson`, `rust`, `nasm`, `perf`, `bpftrace`, `qemu-base`, and both kernel header trees.
- **Malware Analysis & RE**: Static host tools (`rizin`, `radare2`, `gdb`, `strace`, `ltrace`, `binwalk`, `yara`, `nmap`, `tcpdump`) plus **`aether-sandbox`** (`bubblewrap` network-isolated runner + disposable QEMU micro-VM helper).
- **Scientific Computing / ML / Data Science**: Lean base (`OpenBLAS`/`LAPACK`, `gfortran`, Python, `uv`, `pixi`) + **`aether-sci`** scaffolding clean per-project environments (`scipy`, `pytorch-cpu`, `jax-cpu`, `pixi`) without ISO bloat or PEP 668 conflicts.
- **CLI Environment**: `kitty` (inline plots & ligatures), `zsh` + Starship prompt, `tmux`, modular `Neovim`, and modern tools (`rg`, `fd`, `bat`, `eza`, `fzf`, `zoxide`, `btop`, `lazygit`).
- **Experimental ARM64 (`aarch64`)**: Rootfs builder scaffold in [scripts/build-arm.sh](scripts/build-arm.sh) targeting community [Arch Linux ARM](https://archlinuxarm.org/) — see [docs/ARM64.md](docs/ARM64.md).

## Quickstart (Build on Arch Linux / Arch WSL)

> **Note:** Do **not** run `mkarchiso` inside OneDrive/NTFS/DrvFs. Clone onto a native Linux filesystem (`ext4`, `btrfs`, `xfs`).

```bash
# 1. Install build & test dependencies (Arch Linux)
pacman -S --needed archiso qemu-desktop edk2-ovmf git curl tar imagemagick

# 2. Validate repository scripts & configs
./scripts/validate.sh

# 3. Build one or all three editions (add --offline to skip WhiteSur GitHub download)
sudo ./scripts/build-iso.sh --variant live --offline
sudo ./scripts/build-iso.sh --variant install --offline
sudo ./scripts/build-iso.sh --variant vmware --offline
# Or build all three in one go:
sudo ./scripts/build-iso.sh --variant all --offline

# 4. Test in QEMU (UEFI, GL enabled)
./scripts/test-qemu.sh out/aetheros-live-*.iso
```

## Publishing to GitHub & Automated Builds

This repository ships ready for open-source release with:
- [LICENSE](LICENSE) (MIT) & [CONTRIBUTING.md](CONTRIBUTING.md) & [CHANGELOG.md](CHANGELOG.md)
- [.github/workflows/validate.yml](.github/workflows/validate.yml) — runs `validate.sh` + `shellcheck` on every push and PR
- [.github/workflows/build-release.yml](.github/workflows/build-release.yml) — builds all 3 ISO editions (`live`, `install`, `vmware`) + SHA-256 checksums via GitHub Actions (`Actions → Build Release ISOs` or pushing a `v*` tag)

## Common Controls (Windows Keyboard: `Win` = Super)

- **`Win + Space`** — Spotlight launcher (`fuzzel`)
- **`Win + Enter`** — Terminal (`kitty`)
- **`Win + B`** — Browser (`chromium`)
- **`Win + Q`** — Close window (also middle-click its dock icon)
- **`Win + F`** — Maximize column
- **`Win + O`** — Mission Control overview
- **`Win + Arrows`** (or `H/J/K/L`) — Focus windows
- **`Win + N`** — Control Center (`swaync`)
- **`Win + Ctrl + Q`** — Lock screen (`hyprlock`)
- **`Win + Esc`** — Power menu

## Renaming / Rebranding

Edit a single file: [config/distro.env](config/distro.env).

## Documentation

- [docs/BUILD.md](docs/BUILD.md) — Building, testing in QEMU, and flashing to USB
- [docs/HARDWARE-IDEAPAD320.md](docs/HARDWARE-IDEAPAD320.md) — IdeaPad 320 UEFI, Wi-Fi, Intel iGPU & battery notes
- [docs/KEYBINDS.md](docs/KEYBINDS.md) — Niri, `tmux`, `Neovim`, and helper CLI cheat sheet
- [docs/ARM64.md](docs/ARM64.md) — Experimental ARM64 (`aarch64`) build & testing guide
