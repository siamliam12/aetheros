# Lenovo IdeaPad 320 Tuning & Hardware Notes

Hardware profile: **Lenovo IdeaPad 320**, Intel Core i3 (Skylake/Kaby Lake era), **8 GB RAM**, Intel integrated graphics, SSD target.

## BIOS / UEFI Setup

1. Enter BIOS using the **Novo button** (small pinhole beside the power/audio side) or `F2` / `Fn+F2` at power-on.
2. **Boot Mode**: Keep **UEFI** enabled (`systemd-boot` requires UEFI).
3. **Secure Boot**: Set to **Disabled** (Arch kernels are unsigned by default).
4. **SATA Controller Mode**: Keep **AHCI** (required for Linux SSD performance & TRIM).
5. **Fast Boot**: Optional; disabling it makes USB boot selection easier.

## Intel Integrated Graphics (`i915`)

- `mesa`, `vulkan-intel`, and `intel-media-driver` (`LIBVA_DRIVER_NAME=iHD`) are preinstalled for smooth hardware-accelerated video decoding and Wayland compositing.
- `/etc/modprobe.d/intel-igpu.conf` enables `enable_fbc=1` (framebuffer compression) for lower idle power draw on Core i3 iGPUs.
- Verify acceleration after boot:
  ```bash
  glxinfo -B | grep -E 'OpenGL renderer|direct rendering'
  vainfo | head -n 20
  ```

## Wi-Fi & Bluetooth

IdeaPad 320 models shipped with either **Intel (`iwlwifi`)**, **Qualcomm Atheros (`ath10k_pci`)**, or **Realtek (`rtw88`/`r8169`)** cards — all firmware is covered by `linux-firmware` in the ISO.

Check which chipset yours uses:

```bash
lspci -nnk | grep -iA3 network
```

If Wi-Fi ever appears soft-blocked:

```bash
rfkill list
rfkill unblock all
```

## Battery Health & Conservation Mode (`tlp`)

Check TLP status:

```bash
sudo tlp-stat -s
sudo tlp-stat -b
```

On IdeaPad laptops plugged into AC most of the day, you can enable **60% battery conservation mode** using the `ideapad_laptop` kernel driver:

```bash
# Immediate toggle (1 = cap ~60%, 0 = full 100% charge)
echo 1 | sudo tee /sys/bus/platform/drivers/ideapad_acpi/VPC2004:00/conservation_mode
```

Or uncomment `STOP_CHARGE_THRESH_BAT0=1` in `/etc/tlp.d/99-aether-ideapad.conf`.

## Memory & SSD Health

- **zram**: Verify `zstd` compressed swap with `zramctl` and `swapon --show`.
- **TRIM**: `fstrim.timer` runs weekly; SSD mounts already include `discard=async` and `compress=zstd:3`.
- **Snapper rollbacks**: Before risky kernel/driver/compiler experiments, create a manual snapshot:
  ```bash
  sudo snapper -c root create --description "before-kernel-test"
  sudo snapper -c root list
  ```
