#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="__DISTRO_ID__"
iso_label="__ISO_LABEL__"
iso_publisher="__ISO_PUBLISHER__"
iso_application="__DISTRO_NAME__ Live/Install Medium"
iso_version="__DISTRO_VERSION__"
install_dir="__DISTRO_ID__"
buildmodes=('iso')
bootmodes=(
    'bios.syslinux.mbr'
    'bios.syslinux.eltorito'
    'uefi-x64.systemd-boot.esp'
    'uefi-x64.systemd-boot.eltorito'
)
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
file_permissions=(
    ["/etc/shadow"]="0:0:400"
    ["/etc/gshadow"]="0:0:400"
    ["/etc/sudoers.d"]="0:0:750"
    ["/etc/sudoers.d/10-wheel"]="0:0:440"
    ["/etc/sudoers.d/99-live-nopasswd"]="0:0:440"
    ["/root"]="0:0:750"
    ["/root/customize_airootfs.sh"]="0:0:755"
    ["/usr/local/bin/aether-install"]="0:0:755"
    ["/usr/local/bin/aether-sandbox"]="0:0:755"
    ["/usr/local/bin/aether-sci"]="0:0:755"
    ["/usr/local/bin/aether-session"]="0:0:755"
    ["/usr/local/bin/aether-power"]="0:0:755"
    ["/usr/local/bin/aether-welcome"]="0:0:755"
)
