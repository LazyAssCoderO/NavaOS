#!/usr/bin/env bash
set -euo pipefail

WORK="/tmp/lunaria-work"
ROOTFS="${WORK}/rootfs"
ISO_DIR="${WORK}/iso"
OUT_DIR="$(pwd)/out"

rm -rf "${WORK}" "${OUT_DIR}"
mkdir -p "${ROOTFS}" "${ISO_DIR}/live" "${ISO_DIR}/boot/grub" "${OUT_DIR}"

echo "[1/5] Bootstrapping Debian 12 (Bookworm) amd64 rootfs..."
debootstrap --arch=amd64 --variant=minbase bookworm "${ROOTFS}" http://deb.debian.org/debian

cat > "${ROOTFS}/etc/apt/sources.list" <<'EOF'
deb http://deb.debian.org/debian bookworm main contrib non-free non-free-firmware
deb http://deb.debian.org/debian-security bookworm-security main contrib non-free non-free-firmware
deb http://deb.debian.org/debian bookworm-updates main contrib non-free non-free-firmware
EOF

mount --bind /dev "${ROOTFS}/dev"
mount --bind /proc "${ROOTFS}/proc"
mount --bind /sys "${ROOTFS}/sys"

cleanup() {
  umount -lf "${ROOTFS}/dev" 2>/dev/null || true
  umount -lf "${ROOTFS}/proc" 2>/dev/null || true
  umount -lf "${ROOTFS}/sys" 2>/dev/null || true
}
trap cleanup EXIT

echo "[2/5] Installing Kernel, Live-Boot, Xorg, Openbox, Wine, Firefox, Networking & Python Tkinter..."
chroot "${ROOTFS}" dpkg --add-architecture i386
chroot "${ROOTFS}" apt-get update
DEBIAN_FRONTEND=noninteractive chroot "${ROOTFS}" apt-get install -y --no-install-recommends \
  linux-image-amd64 live-boot systemd-sysv \
  network-manager wpasupplicant wireless-tools firmware-linux-free iproute2 curl wget ca-certificates \
  xserver-xorg xinit x11-xserver-utils openbox picom xterm pcmanfm \
  firefox-esr \
  wine wine64 wine32:i386 \
  python3 python3-tk fonts-dejavu fonts-noto-core \
  pulseaudio alsa-utils sudo bash coreutils

echo "lunariaglass" > "${ROOTFS}/etc/hostname"
chroot "${ROOTFS}" passwd -d root

mkdir -p "${ROOTFS}/etc/systemd/system/getty@tty1.service.d"
cat > "${ROOTFS}/etc/systemd/system/getty@tty1.service.d/autologin.conf" <<'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin root --noclear %I $TERM
EOF

cat > "${ROOTFS}/root/.profile" <<'EOF'
if [ -z "$DISPLAY" ] && [ "$(tty)" = "/dev/tty1" ]; then
  exec startx -- vt1 >/tmp/xorg.log 2>&1
fi
EOF

mkdir -p "${ROOTFS}/opt/lunariaglass" "${ROOTFS}/root/.config/openbox" "${ROOTFS}/root/Downloads"
cp src/lunaria_shell.py "${ROOTFS}/opt/lunariaglass/lunaria_shell.py"
chmod +x "${ROOTFS}/opt/lunariaglass/lunaria_shell.py"

cat > "${ROOTFS}/root/.xinitrc" <<'EOF'
#!/bin/sh
xset s off
xset -dpms
xset s noblank
xsetroot -solid "#060913"
xsetroot -cursor_name left_ptr
exec openbox-session
EOF
chmod +x "${ROOTFS}/root/.xinitrc"

cat > "${ROOTFS}/root/.config/openbox/autostart" <<'EOF'
picom -b 2>/dev/null || true
while true; do
  python3 /opt/lunariaglass/lunaria_shell.py
  sleep 0.5
done &
EOF
chmod +x "${ROOTFS}/root/.config/openbox/autostart"

chroot "${ROOTFS}" apt-get clean
rm -rf "${ROOTFS}/var/lib/apt/lists/"*

echo "[3/5] Copying kernel and live initrd..."
cp "${ROOTFS}"/boot/vmlinuz-* "${ISO_DIR}/live/vmlinuz"
cp "${ROOTFS}"/boot/initrd.img-* "${ISO_DIR}/live/initrd.img"

echo "[4/5] Building SquashFS live filesystem..."
cleanup
mksquashfs "${ROOTFS}" "${ISO_DIR}/live/filesystem.squashfs" -comp xz -noappend

echo "[5/5] Generating GRUB bootloader and hybrid ISO..."
cat > "${ISO_DIR}/boot/grub/grub.cfg" <<'EOF'
set timeout=2
set default=0

menuentry "LunariaGlass OS (Phoenix Edition - Wine + Browser + Liquid UI)" {
    linux /live/vmlinuz boot=live quiet splash
    initrd /live/initrd.img
}

menuentry "LunariaGlass OS (Safe Graphics Mode)" {
    linux /live/vmlinuz boot=live nomodeset
    initrd /live/initrd.img
}
EOF

grub-mkrescue -o "${OUT_DIR}/lunariaglass-wine-amd64.iso" "${ISO_DIR}" -- -volid "LUNARIAGLASS"
ls -lh "${OUT_DIR}/lunariaglass-wine-amd64.iso"
