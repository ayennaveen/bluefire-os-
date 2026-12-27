#!/usr/bin/env bash
# Blue Fire OS 1-Click Gaming & GPU Driver Setup (0 MB ISO bloat)
set -euo pipefail

echo "========================================================"
echo "  Blue Fire OS v0.5.2 — Gaming & GPU Driver Setup"
echo "========================================================"
echo ""

GPU_INFO="$(lspci | grep -iE 'vga|3d' || true)"
echo "Detected GPU(s):"
printf '%s\n' "${GPU_INFO:-Unknown}"
echo ""

# Enable [multilib] in /etc/pacman.conf if commented out
if grep -q '^#\[multilib\]$' /etc/pacman.conf; then
    echo ">>> Enabling [multilib] repository..."
    sudo sed -i '/^#\[multilib\]$/{s/^#//;n;s/^#//}' /etc/pacman.conf
fi

echo ">>> Refreshing package databases..."
sudo pacman -Sy

PKGS=(lutris gamemode lib32-gamemode)

if printf '%s\n' "$GPU_INFO" | grep -qi 'nvidia'; then
    echo ">>> NVIDIA GPU detected (e.g., RTX 4060). Installing nvidia-open + Vulkan + Lutris + GameMode..."
    PKGS+=(nvidia-open nvidia-utils lib32-nvidia-utils vulkan-icd-loader lib32-vulkan-icd-loader)
elif printf '%s\n' "$GPU_INFO" | grep -qiE 'amd|radeon|ati'; then
    echo ">>> AMD GPU detected. Installing Mesa + vulkan-radeon + Lutris + GameMode..."
    PKGS+=(mesa lib32-mesa vulkan-radeon)
else
    echo ">>> Intel GPU detected (e.g., i3-8130U / UHD 620). Installing Mesa + vulkan-intel + Lutris + GameMode..."
    PKGS+=(mesa lib32-mesa vulkan-intel)
fi

echo ">>> Installing: ${PKGS[*]}"
sudo pacman -S --needed --noconfirm "${PKGS[@]}"

echo ">>> Cleaning package cache to protect 20 GB partitions..."
sudo pacman -Sc --noconfirm

echo ""
echo "Done! Reboot now to activate GPU drivers"
read -r -p "Press Enter to close..." _
