# AetherOS Keybinds & CLI Reference

> `Mod` is the **Super / Windows** key.

## Niri Desktop & Navigation

| Shortcut | Action |
|---|---|
| `Mod + Space` | Spotlight-style launcher (`fuzzel`) |
| `Mod + Return` | Open `kitty` terminal |
| `Mod + E` | Open file manager (`thunar`) |
| `Mod + O` | Mission Control overview |
| `Mod + Q` | Close focused window |
| `Mod + H / J / K / L` (or Arrows) | Focus left / down / up / right |
| `Mod + Shift + H / J / K / L` | Move column / window |
| `Mod + R` / `Mod + Shift + R` | Cycle column width / window height preset |
| `Mod + F` / `Mod + Shift + F` | Maximize column / Fullscreen |
| `Mod + C` | Center focused column |
| `Mod + T` | Toggle floating mode |
| `Mod + [` / `Mod + ]` | Consume / expel window into column |
| `Mod + 1..5` | Switch workspace 1–5 |
| `Mod + Shift + 1..5` | Move column to workspace 1–5 |
| `Mod + N` | Toggle Control Center (`swaync`) |
| `Mod + V` | Clipboard history (`cliphist` + `fuzzel`) |
| `Mod + Shift + S` | Region screenshot |
| `Print` / `Alt + Print` | Screen / window screenshot |
| `Mod + Ctrl + Q` | Lock screen (`hyprlock`) |
| `Mod + Escape` | Power menu |
| `Mod + Shift + /` | Built-in Niri hotkey overlay |
| `Mod + Shift + E` | Quit Niri session |

## Trackpad Gestures

- **Two-finger scroll**: Natural scrolling (macOS-style)
- **Tap to click**: Enabled (with disable-while-typing)
- **Three-finger horizontal swipe**: Smoothly scroll Niri columns

## `tmux` (Prefix: `Ctrl + Space`)

| Key | Action |
|---|---|
| `Prefix + \|` | Split horizontally (in current dir) |
| `Prefix + -` | Split vertically (in current dir) |
| `Prefix + c` | New window (in current dir) |
| `Prefix + h/j/k/l` | Navigate panes |
| `Prefix + H/J/K/L` | Resize panes |
| `Prefix + [` then `v` / `y` | Vi copy mode → Wayland clipboard (`wl-copy`) |
| `Prefix + r` | Reload `~/.tmux.conf` |

## Neovim (`Leader`: `Space`)

| Key | Action |
|---|---|
| `<leader>w` / `<leader>q` | Save / Quit |
| `<leader>e` | Toggle file explorer (`netrw`) |
| `Ctrl + h/j/k/l` | Navigate splits |
| `<leader>bn` / `<leader>bp` | Next / Previous buffer |
| `Esc` | Clear search highlight |

## Built-in Domain Helpers

```bash
# Install onto SSD (Btrfs + zstd + Snapper + optional LUKS2)
sudo aether-install

# Scientific computing & ML project templates (uv / pixi)
aether-sci list
aether-sci new scipy ~/research/my-sim
aether-sci new pytorch-cpu ~/research/my-ml
aether-sci new jax-cpu ~/research/my-jax
aether-sci new pixi ~/research/my-cpp-py

# Malware analysis & reverse engineering isolation
aether-sandbox bwrap ./samples rizin ./binary
aether-sandbox bwrap --rw ./work /bin/sh
aether-sandbox vm-create ~/vms/re-box.qcow2 8
aether-sandbox vm-run ~/vms/re-box.qcow2 --iso /path/to/alpine.iso --ram 1024

# Snapshots & rollbacks (installed system)
sudo snapper list
```
