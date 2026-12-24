#!/usr/bin/env bash
set -euo pipefail

PUB_KEY="${BLUEFIRE_BUILDER_PUBKEY:-}"
if [ -z "$PUB_KEY" ] && [ -f /tmp/builder_pub_key ]; then
  PUB_KEY="$(cat /tmp/builder_pub_key)"
fi
if [ -z "$PUB_KEY" ]; then
  echo "Error: missing builder SSH public key" >&2
  exit 1
fi

echo ">>> Configuring fallback Arch mirrors and waiting for network..."
for _ in $(seq 1 30); do
  if curl -fsI --max-time 5 https://geo.mirror.pkgbuild.com >/dev/null 2>&1 || curl -fsI --max-time 5 https://mirrors.kernel.org >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

if ! grep -q '^DisableDownloadTimeout' /etc/pacman.conf; then
  sed -i '/^\[options\]/a DisableDownloadTimeout' /etc/pacman.conf
fi
cat <<'EOF' > /etc/pacman.d/mirrorlist
Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch
Server = https://mirrors.kernel.org/archlinux/$repo/os/$arch
Server = https://mirror.rackspace.com/archlinux/$repo/os/$arch
EOF

echo ">>> Partitioning /dev/sda (25 GB BlueFire-Builder disk)..."
umount -R /mnt >/dev/null 2>&1 || true
wipefs -af /dev/sda
printf 'label: dos\n,,L,*\n' | sfdisk /dev/sda
blockdev --rereadpt /dev/sda || sleep 2
mkfs.ext4 -F -L BLUEFIRE_BUILDER /dev/sda1
mount /dev/sda1 /mnt

echo ">>> Installing Arch Linux + archiso + VirtualBox Guest Additions..."
pacman -Sy --noconfirm archlinux-keyring
pacstrap -K /mnt \
  base linux grub archiso git python openssh sudo rsync squashfs-tools e2fsprogs util-linux virtualbox-guest-utils-nox

echo ">>> Generating fstab, swapfile, and Shared Folder mounts..."
genfstab -U /mnt >> /mnt/etc/fstab
fallocate -l 4G /mnt/swapfile
chmod 600 /mnt/swapfile
mkswap /mnt/swapfile
printf '/swapfile none swap defaults 0 0\n' >> /mnt/etc/fstab

mkdir -p /mnt/mnt/bluefire-repo /mnt/mnt/iso-out /mnt/mnt/pkg-cache
cat >> /mnt/etc/fstab <<'FSTAB_EOF'
bluefire_repo /mnt/bluefire-repo vboxsf defaults,uid=0,gid=0,nofail,x-systemd.automount 0 0
bluefire_iso /mnt/iso-out vboxsf defaults,uid=0,gid=0,nofail,x-systemd.automount 0 0
bluefire_cache /mnt/pkg-cache vboxsf defaults,uid=0,gid=0,nofail,x-systemd.automount 0 0
FSTAB_EOF

cp -f /etc/pacman.d/mirrorlist /mnt/etc/pacman.d/mirrorlist
sed -i '/^#\[multilib\]$/{s/^#//;n;s/^#//}' /mnt/etc/pacman.conf
if ! grep -q '^DisableDownloadTimeout' /mnt/etc/pacman.conf; then
  sed -i '/^\[options\]/a DisableDownloadTimeout' /mnt/etc/pacman.conf
fi
if grep -qE '^#?CacheDir\s*=' /mnt/etc/pacman.conf; then
  sed -i 's|^#*CacheDir\s*=.*|CacheDir = /mnt/pkg-cache/|' /mnt/etc/pacman.conf
else
  sed -i '/^\[options\]/a CacheDir = /mnt/pkg-cache/' /mnt/etc/pacman.conf
fi

echo ">>> Configuring SSH, vboxservice, networkd, and GRUB..."
arch-chroot /mnt /bin/bash -s "$PUB_KEY" <<'CHROOT_EOF'
set -euo pipefail
PUB_KEY="$1"

ln -sf /usr/share/zoneinfo/UTC /etc/localtime
hwclock --systohc || true
echo "bluefire-builder" > /etc/hostname

sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

mkdir -p /etc/systemd/network
cat > /etc/systemd/network/20-wired.network <<'NET_EOF'
[Match]
Name=en* eth*

[Network]
DHCP=yes
NET_EOF

printf 'vboxguest\nvboxsf\n' > /etc/modules-load.d/virtualbox.conf
systemctl enable systemd-networkd systemd-resolved sshd vboxservice

mkdir -p /root/.ssh /opt/bluefire-repo-cache /opt/bluefire-src
chmod 700 /root/.ssh
printf '%s\n' "$PUB_KEY" > /root/.ssh/authorized_keys
chmod 600 /root/.ssh/authorized_keys

if ! grep -q '^PermitRootLogin prohibit-password' /etc/ssh/sshd_config; then
  echo "PermitRootLogin prohibit-password" >> /etc/ssh/sshd_config
fi

grub-install --target=i386-pc /dev/sda
grub-mkconfig -o /boot/grub/grub.cfg
CHROOT_EOF

sync
umount -R /mnt
echo ">>> BlueFire-Builder install complete! Powering off..."
systemctl poweroff
