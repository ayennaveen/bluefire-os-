#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="${BLUEFIRE_REPO_DIR:-$(cd -- "$SCRIPT_DIR/.." && pwd)}"
PROFILE_DIR="${BLUEFIRE_PROFILE_DIR:-/tmp/bluefire-profile}"
WORK_DIR="${BLUEFIRE_WORK_DIR:-/tmp/work}"
BUILD_LOGS="${BLUEFIRE_BUILD_LOGS:-/tmp/build-logs}"
REPO_CACHE="${BLUEFIRE_REPO_CACHE:-}"
OFFLINE="${BLUEFIRE_OFFLINE:-0}"
FAST="${BLUEFIRE_FAST:-0}"
PKG_CACHE="${BLUEFIRE_PKG_CACHE:-}"

cd "$REPO_DIR"
df -h

rm -rf "$PROFILE_DIR" "$WORK_DIR" "$BUILD_LOGS" /tmp/nordic-kde /tmp/nordic /tmp/smart-video-wallpaper /tmp/glassy-monitor /tmp/bf-themes
mkdir -p "$BUILD_LOGS"
cp -r /usr/share/archiso/configs/releng "$PROFILE_DIR"

# Enable [multilib] repository and DisableDownloadTimeout in pacman.conf
sed -i '/^#\[multilib\]$/{s/^#//;n;s/^#//}' "$PROFILE_DIR/pacman.conf"
if ! grep -q '^DisableDownloadTimeout' "$PROFILE_DIR/pacman.conf"; then
  sed -i '/^\[options\]/a DisableDownloadTimeout' "$PROFILE_DIR/pacman.conf"
fi

# Use custom pacman cache directory if configured
if [ -n "$PKG_CACHE" ]; then
  mkdir -p "$PKG_CACHE"
  if grep -qE '^#?CacheDir\s*=' "$PROFILE_DIR/pacman.conf"; then
    sed -i -E "s|^#?CacheDir\s*=.*|CacheDir = ${PKG_CACHE}/|" "$PROFILE_DIR/pacman.conf"
  else
    sed -i "/^\[options\]/a CacheDir = ${PKG_CACHE}/" "$PROFILE_DIR/pacman.conf"
  fi
fi

# Remove releng VirtualBox guest package (real-hardware daily driver)
sed -i '/^virtualbox-guest-utils-nox$/d' "$PROFILE_DIR/packages.x86_64"

# Append Blue Fire OS packages without duplicates
while IFS= read -r pkg || [ -n "$pkg" ]; do
  pkg="${pkg%%#*}"
  pkg="${pkg#"${pkg%%[![:space:]]*}"}"
  pkg="${pkg%"${pkg##*[![:space:]]}"}"
  [ -z "$pkg" ] && continue
  if ! grep -qxF "$pkg" "$PROFILE_DIR/packages.x86_64"; then
    printf '%s\n' "$pkg" >> "$PROFILE_DIR/packages.x86_64"
  fi
done < archiso/packages.add

# Disable/mask wait-online, tty1 auto-getty race, plasmalogin conflict, & unneeded background daemons
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/systemd-networkd.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/systemd-networkd-wait-online.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager-wait-online.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/iwd.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/vboxservice.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/firewalld.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/cups.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/ModemManager.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/brltty.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/systemd-time-wait-sync.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/sysinit.target.wants/systemd-time-wait-sync.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/network-online.target.wants/systemd-networkd-wait-online.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/network-online.target.wants/NetworkManager-wait-online.service"
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/network-online.target.wants/systemd-time-wait-sync.service"
rm -rf "$PROFILE_DIR/airootfs/etc/systemd/system/getty@tty1.service.d"
mkdir -p "$PROFILE_DIR/airootfs/etc/systemd/system"
for masked_svc in \
  NetworkManager-wait-online.service \
  systemd-networkd-wait-online.service \
  systemd-time-wait-sync.service \
  plasmalogin.service \
  ModemManager.service \
  brltty.service \
  pcscd.service \
  lvm2-monitor.service; do
  ln -sf /dev/null "$PROFILE_DIR/airootfs/etc/systemd/system/$masked_svc"
done

# Disable copytoram=auto so Live ISO streams on demand instead of pinning SquashFS into RAM
for entry in "$PROFILE_DIR"/efiboot/loader/entries/*.conf; do
  [ -f "$entry" ] || continue
  if grep -q '^options ' "$entry" && ! grep -q 'copytoram=' "$entry"; then
    sed -i 's/^options \(.*\)/options \1 copytoram=n/' "$entry"
  fi
done
if [ -f "$PROFILE_DIR/grub/grub.cfg" ]; then
  sed -i '/linux .*archisosearchuuid/{/copytoram=/!s|$| copytoram=n|}' "$PROFILE_DIR/grub/grub.cfg"
fi
for scfg in "$PROFILE_DIR"/syslinux/*.cfg; do
  [ -f "$scfg" ] || continue
  sed -i '/APPEND .*archisosearchuuid/{/copytoram=/!s|$| copytoram=n|}' "$scfg"
done

# Layer custom airootfs overlay
cp -a archiso/airootfs/. "$PROFILE_DIR/airootfs/"

# Keep custom os-release out of pre-pacstrap /usr/lib/os-release (owned by filesystem package);
# 99-bluefire-os-release.hook installs it from /usr/share/bluefire/os-release after pacstrap.
mkdir -p "$PROFILE_DIR/airootfs/usr/share/bluefire"
cp -f archiso/airootfs/etc/os-release "$PROFILE_DIR/airootfs/usr/share/bluefire/os-release"
rm -f "$PROFILE_DIR/airootfs/usr/lib/os-release"

# Pre-select Plasma (Wayland) as the default SDDM session for user bluefire
mkdir -p "$PROFILE_DIR/airootfs/var/lib/sddm"
cat <<'EOF' > "$PROFILE_DIR/airootfs/var/lib/sddm/state.conf"
[Last]
User=bluefire
Session=/usr/share/wayland-sessions/plasma.desktop
EOF

fetch_git_repo() {
  local url="$1"
  local cache_name="$2"
  local dest="$3"
  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"

  if [ -n "$REPO_CACHE" ]; then
    mkdir -p "$REPO_CACHE"
    local cached="$REPO_CACHE/$cache_name"
    if [ -d "$cached" ] && [ -n "$(ls -A "$cached" 2>/dev/null)" ]; then
      echo ">>> Using cached repo: $cache_name"
      cp -a "$cached" "$dest"
      return 0
    fi
    if [ "$OFFLINE" = "1" ]; then
      echo "::error::Offline mode enabled and repo '$cache_name' not found in $REPO_CACHE"
      return 1
    fi
    echo ">>> Cloning $url -> $cached"
    git clone --depth 1 "$url" "$cached"
    cp -a "$cached" "$dest"
    return 0
  fi

  if [ "$OFFLINE" = "1" ]; then
    echo "::error::Offline mode enabled without BLUEFIRE_REPO_CACHE for $cache_name"
    return 1
  fi
  echo ">>> Cloning $url -> $dest"
  git clone --depth 1 "$url" "$dest"
}

# Install Nordic KDE theme components from EliverLara/Nordic-kde & EliverLara/Nordic
fetch_git_repo "https://github.com/EliverLara/Nordic-kde.git" "Nordic-kde" /tmp/nordic-kde
fetch_git_repo "https://github.com/EliverLara/Nordic.git" "Nordic" /tmp/nordic

mkdir -p "$PROFILE_DIR/airootfs/usr/share/plasma/desktoptheme/Nordic"
cp -a /tmp/nordic-kde/. "$PROFILE_DIR/airootfs/usr/share/plasma/desktoptheme/Nordic/"
rm -rf "$PROFILE_DIR/airootfs/usr/share/plasma/desktoptheme/Nordic/.git"
cat <<'EOF' > "$PROFILE_DIR/airootfs/usr/share/plasma/desktoptheme/Nordic/metadata.json"
{
    "KPackageStructure": "Plasma/Theme",
    "KPlugin": {
        "Authors": [
            {
                "Email": "eliverlara@gmail.com",
                "Name": "EliverLara"
            }
        ],
        "Category": "Plasma Theme",
        "Description": "Nordic dark theme for KDE Plasma",
        "Id": "Nordic",
        "License": "CC-BY-SA-4.0",
        "Name": "Nordic",
        "Version": "1.0.1",
        "Website": "https://github.com/EliverLara/Nordic-kde"
    },
    "X-Plasma-API": "6.0"
}
EOF

mkdir -p "$PROFILE_DIR/airootfs/usr/share/plasma/look-and-feel"
cp -a /tmp/nordic/kde/plasma/look-and-feel/Nordic "$PROFILE_DIR/airootfs/usr/share/plasma/look-and-feel/"

mkdir -p "$PROFILE_DIR/airootfs/usr/share/color-schemes"
cp -f /tmp/nordic/kde/colorschemes/Nordic.colors "$PROFILE_DIR/airootfs/usr/share/color-schemes/Nordic.colors"

mkdir -p "$PROFILE_DIR/airootfs/usr/share/aurorae/themes"
cp -a /tmp/nordic/kde/aurorae/Nordic "$PROFILE_DIR/airootfs/usr/share/aurorae/themes/"

mkdir -p "$PROFILE_DIR/airootfs/usr/share/Kvantum"
cp -a /tmp/nordic/kde/kvantum/Nordic "$PROFILE_DIR/airootfs/usr/share/Kvantum/"

mkdir -p "$PROFILE_DIR/airootfs/usr/share/sddm/themes"
cp -a /tmp/nordic/kde/sddm/Nordic "$PROFILE_DIR/airootfs/usr/share/sddm/themes/"

mkdir -p "$PROFILE_DIR/airootfs/usr/share/konsole"
cp -f /tmp/nordic/kde/konsole/Nordic.colorscheme "$PROFILE_DIR/airootfs/usr/share/konsole/Nordic.colorscheme"

rm -rf /tmp/nordic-kde /tmp/nordic

# Install Smart Video Wallpaper Reborn for KDE Desktop & Lock Screen video wallpapers
fetch_git_repo "https://github.com/luisbocanegra/plasma-smart-video-wallpaper-reborn.git" "plasma-smart-video-wallpaper-reborn" /tmp/smart-video-wallpaper
mkdir -p "$PROFILE_DIR/airootfs/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn"
cp -a /tmp/smart-video-wallpaper/package/. "$PROFILE_DIR/airootfs/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn/"
if [ -f "$PROFILE_DIR/airootfs/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn/contents/ui/tools/gdbus_get_signal.sh" ]; then
  chmod 755 "$PROFILE_DIR/airootfs/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn/contents/ui/tools/gdbus_get_signal.sh"
fi
rm -rf /tmp/smart-video-wallpaper

# Install Liquid Glass System Monitor (Muddyblack/kde-glassy-system-monitor)
SHARE_DIR="$PROFILE_DIR/airootfs/usr/share"
MONITORS_DIR="$SHARE_DIR/bluefire/monitors"
mkdir -p "$MONITORS_DIR" "$SHARE_DIR/plasma/plasmoids"

fetch_git_repo "https://github.com/Muddyblack/kde-glassy-system-monitor.git" "kde-glassy-system-monitor" /tmp/glassy-monitor
if [ -d /tmp/glassy-monitor/package ]; then
  mkdir -p "$SHARE_DIR/plasma/plasmoids/org.muddyblack.glassySystemMonitor"
  cp -a /tmp/glassy-monitor/package/. "$SHARE_DIR/plasma/plasmoids/org.muddyblack.glassySystemMonitor/"
  if [ -f /tmp/glassy-monitor/package/icon.png ]; then
    mkdir -p "$SHARE_DIR/icons/hicolor/128x128/apps"
    cp -f /tmp/glassy-monitor/package/icon.png "$SHARE_DIR/icons/hicolor/128x128/apps/org.muddyblack.glassySystemMonitor.png"
  fi
fi
mkdir -p "$MONITORS_DIR/kde-glassy-system-monitor"
cp -a /tmp/glassy-monitor/. "$MONITORS_DIR/kde-glassy-system-monitor/"
rm -rf "$MONITORS_DIR/kde-glassy-system-monitor/.git" /tmp/glassy-monitor

# Install 5 Curated KDE Plasma 6 Switchable Themes (Nothing OS, WhiteSur, Utterly Nord, Graphite, Leaf)
BF_TMP="/tmp/bf-themes"
mkdir -p "$BF_TMP" "$SHARE_DIR/plasma/desktoptheme" "$SHARE_DIR/plasma/look-and-feel" \
  "$SHARE_DIR/color-schemes" "$SHARE_DIR/aurorae/themes" "$SHARE_DIR/Kvantum" \
  "$SHARE_DIR/konsole" "$SHARE_DIR/wallpapers"

# 1. Nothing OS (Contraill/Nothing-Kde-Theme)
install_theme_nothing() {
  fetch_git_repo "https://github.com/Contraill/Nothing-Kde-Theme.git" "Nothing-Kde-Theme" "$BF_TMP/nothing"
  [ -d "$BF_TMP/nothing/plasma/desktoptheme/NothingPlasmaDark" ] && cp -a "$BF_TMP/nothing/plasma/desktoptheme/NothingPlasmaDark" "$SHARE_DIR/plasma/desktoptheme/"
  [ -d "$BF_TMP/nothing/plasma/look-and-feel/com.nothingplasma.dark" ] && cp -a "$BF_TMP/nothing/plasma/look-and-feel/com.nothingplasma.dark" "$SHARE_DIR/plasma/look-and-feel/"
  [ -f "$BF_TMP/nothing/color-schemes/NothingPlasmaDark.colors" ] && cp -f "$BF_TMP/nothing/color-schemes/NothingPlasmaDark.colors" "$SHARE_DIR/color-schemes/"
  if [ -d "$BF_TMP/nothing/wallpapers/dark" ]; then
    mkdir -p "$SHARE_DIR/wallpapers/NothingDark"
    cp -a "$BF_TMP/nothing/wallpapers/dark/." "$SHARE_DIR/wallpapers/NothingDark/"
  fi
}

# 2. macOS Liquid Glass (vinceliuice/WhiteSur-kde)
install_theme_whitesur() {
  fetch_git_repo "https://github.com/vinceliuice/WhiteSur-kde.git" "WhiteSur-kde" "$BF_TMP/whitesur"
  for dt in WhiteSurLiquid-dark WhiteSur-dark; do
    [ -d "$BF_TMP/whitesur/plasma/desktoptheme/$dt" ] && cp -a "$BF_TMP/whitesur/plasma/desktoptheme/$dt" "$SHARE_DIR/plasma/desktoptheme/"
  done
  for cs in WhiteSurLiquidDark.colors WhiteSurDark.colors; do
    [ -f "$BF_TMP/whitesur/color-schemes/$cs" ] && cp -f "$BF_TMP/whitesur/color-schemes/$cs" "$SHARE_DIR/color-schemes/"
  done
  [ -d "$BF_TMP/whitesur/Kvantum/WhiteSur" ] && cp -a "$BF_TMP/whitesur/Kvantum/WhiteSur" "$SHARE_DIR/Kvantum/"
  if [ -d "$BF_TMP/whitesur/aurorae/main/WhiteSur-dark" ]; then
    local aw="$SHARE_DIR/aurorae/themes/WhiteSur-dark"
    mkdir -p "$aw"
    cp -a "$BF_TMP/whitesur/aurorae/main/WhiteSur-dark/." "$aw/"
    [ -d "$BF_TMP/whitesur/aurorae/common/assets-dark" ] && cp -f "$BF_TMP/whitesur/aurorae/common/assets-dark/"*.svg "$aw/" || true
    [ -f "$BF_TMP/whitesur/aurorae/main/WhiteSur-darkrc" ] && cp -f "$BF_TMP/whitesur/aurorae/main/WhiteSur-darkrc" "$aw/WhiteSur-darkrc" || true
    [ -f "$BF_TMP/whitesur/aurorae/metadata.desktop" ] && cp -f "$BF_TMP/whitesur/aurorae/metadata.desktop" "$aw/metadata.desktop" && sed -i 's/WhiteSur/WhiteSur-dark/g' "$aw/metadata.desktop" || true
    [ -f "$BF_TMP/whitesur/aurorae/metadata.json" ] && cp -f "$BF_TMP/whitesur/aurorae/metadata.json" "$aw/metadata.json" && sed -i 's/WhiteSur/WhiteSur-dark/g' "$aw/metadata.json" || true
  fi
  if [ -d "$BF_TMP/whitesur/wallpaper/WhiteSur-dark" ]; then
    cp -a "$BF_TMP/whitesur/wallpaper/WhiteSur-dark" "$SHARE_DIR/wallpapers/WhiteSur-dark"
  fi
}

# 3. Frosted Arctic Blur (HimDek/Utterly-Nord-Plasma)
install_theme_utterly_nord() {
  fetch_git_repo "https://github.com/HimDek/Utterly-Nord-Plasma.git" "Utterly-Nord-Plasma" "$BF_TMP/utterly-nord"
  [ -f "$BF_TMP/utterly-nord/UtterlyNord.colors" ] && cp -f "$BF_TMP/utterly-nord/UtterlyNord.colors" "$SHARE_DIR/color-schemes/"
  [ -f "$BF_TMP/utterly-nord/Utterly-Nord-Konsole.colorscheme" ] && cp -f "$BF_TMP/utterly-nord/Utterly-Nord-Konsole.colorscheme" "$SHARE_DIR/konsole/"
  if [ -d "$BF_TMP/utterly-nord/kvantum" ]; then
    mkdir -p "$SHARE_DIR/Kvantum/Utterly-Nord"
    cp -a "$BF_TMP/utterly-nord/kvantum/." "$SHARE_DIR/Kvantum/Utterly-Nord/"
  fi
  if [ -d "$BF_TMP/utterly-nord/look-and-feel" ]; then
    mkdir -p "$SHARE_DIR/plasma/look-and-feel/Utterly-Nord"
    cp -a "$BF_TMP/utterly-nord/look-and-feel/." "$SHARE_DIR/plasma/look-and-feel/Utterly-Nord/"
  fi
  if [ -d "$BF_TMP/utterly-nord/wallpaper" ]; then
    mkdir -p "$SHARE_DIR/wallpapers/Utterly-Nord"
    cp -a "$BF_TMP/utterly-nord/wallpaper/." "$SHARE_DIR/wallpapers/Utterly-Nord/"
  fi
}

# 4. Graphite Minimal (vinceliuice/Graphite-kde-theme)
install_theme_graphite() {
  fetch_git_repo "https://github.com/vinceliuice/Graphite-kde-theme.git" "Graphite-kde-theme" "$BF_TMP/graphite"
  [ -d "$BF_TMP/graphite/plasma/desktoptheme/Graphite-dark" ] && cp -a "$BF_TMP/graphite/plasma/desktoptheme/Graphite-dark" "$SHARE_DIR/plasma/desktoptheme/"
  [ -f "$BF_TMP/graphite/color-schemes/GraphiteDark.colors" ] && cp -f "$BF_TMP/graphite/color-schemes/GraphiteDark.colors" "$SHARE_DIR/color-schemes/"
  [ -d "$BF_TMP/graphite/aurorae/Graphite-dark-round" ] && cp -a "$BF_TMP/graphite/aurorae/Graphite-dark-round" "$SHARE_DIR/aurorae/themes/"
  [ -d "$BF_TMP/graphite/Kvantum/Graphite" ] && cp -a "$BF_TMP/graphite/Kvantum/Graphite" "$SHARE_DIR/Kvantum/"
  if [ -d "$BF_TMP/graphite/wallpaper/Graphite-dark" ]; then
    cp -a "$BF_TMP/graphite/wallpaper/Graphite-dark" "$SHARE_DIR/wallpapers/Graphite-dark"
  fi
}

# 5. Leaf KDE Forest Green (qewer33/leaf-kde)
install_theme_leaf() {
  fetch_git_repo "https://github.com/qewer33/leaf-kde.git" "leaf-kde" "$BF_TMP/leaf"
  [ -d "$BF_TMP/leaf/desktoptheme/Leaf" ] && cp -a "$BF_TMP/leaf/desktoptheme/Leaf" "$SHARE_DIR/plasma/desktoptheme/"
  [ -f "$BF_TMP/leaf/color-schemes/LeafDark.colors" ] && cp -f "$BF_TMP/leaf/color-schemes/LeafDark.colors" "$SHARE_DIR/color-schemes/"
  [ -d "$BF_TMP/leaf/aurorae/leaf-dark" ] && cp -a "$BF_TMP/leaf/aurorae/leaf-dark" "$SHARE_DIR/aurorae/themes/"
  [ -d "$BF_TMP/leaf/look-and-feel/leaf-dark" ] && cp -a "$BF_TMP/leaf/look-and-feel/leaf-dark" "$SHARE_DIR/plasma/look-and-feel/"
  [ -f "$BF_TMP/leaf/konsole/Leaf Dark.colorscheme" ] && cp -f "$BF_TMP/leaf/konsole/Leaf Dark.colorscheme" "$SHARE_DIR/konsole/"
  if [ -d "$BF_TMP/leaf/wallpapers/leaf-dark" ]; then
    cp -a "$BF_TMP/leaf/wallpapers/leaf-dark" "$SHARE_DIR/wallpapers/leaf-dark"
  fi
}

for tfn in install_theme_nothing install_theme_whitesur install_theme_utterly_nord install_theme_graphite install_theme_leaf; do
  echo ">>> Installing $tfn..."
  set +e
  ( set -e; "$tfn" )
  rc=$?
  set -e
  if [ "$rc" -ne 0 ]; then
    echo "::warning::Theme step $tfn returned exit $rc; continuing ISO build"
  fi
done
rm -rf "$BF_TMP"

# Ensure executable permissions on Blue Fire OS scripts and GUI apps
chmod 755 "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-"*

# Ensure systemd graphical target & unit symlinks are valid POSIX symlinks
mkdir -p "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants"
ln -sf /usr/lib/systemd/system/graphical.target "$PROFILE_DIR/airootfs/etc/systemd/system/default.target"
ln -sf /usr/lib/systemd/system/sddm.service "$PROFILE_DIR/airootfs/etc/systemd/system/display-manager.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/bluetooth.service "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/bluetooth.service"
ln -sf /usr/lib/systemd/system/power-profiles-daemon.service "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/power-profiles-daemon.service"
ln -sf /usr/lib/systemd/system/earlyoom.service "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/earlyoom.service"

# Configure ISO metadata, SquashFS compression (lz4 for --fast, zstd for release), and file permissions
COMP_MODE="zstd -15"
IMAGE_TOOL_OPTS="('-comp' 'zstd' '-Xcompression-level' '15')"
if [ "$FAST" = "1" ]; then
  COMP_MODE="lz4"
  IMAGE_TOOL_OPTS="('-comp' 'lz4')"
fi
sed -i 's/^iso_name=.*/iso_name="bluefire-os"/' "$PROFILE_DIR/profiledef.sh"
sed -i 's/^iso_label=.*/iso_label="BLUEFIRE_OS"/' "$PROFILE_DIR/profiledef.sh"
sed -i 's|^iso_publisher=.*|iso_publisher="Blue Fire OS <https://github.com/ayennaveen/bluefire-os->"|' "$PROFILE_DIR/profiledef.sh"
sed -i 's/^iso_application=.*/iso_application="Blue Fire OS v0.6.3 (KDE Plasma 6 Animated) Live Desktop"/' "$PROFILE_DIR/profiledef.sh"
sed -i "s|^airootfs_image_tool_options=.*|airootfs_image_tool_options=${IMAGE_TOOL_OPTS}|" "$PROFILE_DIR/profiledef.sh"
sed -i '/^file_permissions=(/a \  ["/usr/local/bin/bluefire-glass-toggle"]="0:0:755"\n  ["/usr/local/bin/bluefire-desktop-setup"]="0:0:755"\n  ["/usr/local/bin/bluefire-layout"]="0:0:755"\n  ["/usr/local/bin/bluefire-apps"]="0:0:755"\n  ["/usr/local/bin/bluefire-clean"]="0:0:755"\n  ["/usr/local/bin/bluefire-control-center"]="0:0:755"\n  ["/usr/local/bin/bluefire-glass-studio"]="0:0:755"\n  ["/usr/local/bin/bluefire-wallpaper-hub"]="0:0:755"\n  ["/usr/local/bin/bluefire-drop-caches"]="0:0:755"\n  ["/usr/local/bin/bluefire-logout"]="0:0:755"\n  ["/usr/local/bin/bluefire-power-menu"]="0:0:755"\n  ["/usr/local/bin/bluefire-gaming-setup.sh"]="0:0:755"\n  ["/usr/local/bin/bluefire-themes"]="0:0:755"\n  ["/usr/local/bin/bluefire-widgets"]="0:0:755"\n  ["/var/lib/sddm/state.conf"]="0:0:644"\n  ["/etc/shadow"]="0:0:400"\n  ["/etc/sudoers.d"]="0:0:750"\n  ["/etc/sudoers.d/10-bluefire"]="0:0:440"' "$PROFILE_DIR/profiledef.sh"

# Pre-build validation checks
echo "=== Pre-build validation (Blue Fire OS v0.6.3 KDE Plasma 6 — 9 Themes, Widgets & Scale, compression: $COMP_MODE) ==="
grep -qxF "[multilib]" "$PROFILE_DIR/pacman.conf"
dups="$(grep -vE '^\s*(#|$)' "$PROFILE_DIR/packages.x86_64" | sort | uniq -d || true)"
if [ -n "$dups" ]; then
  echo "::error::Duplicate packages detected: $dups"
  exit 1
fi
if grep -qE '^virtualbox-guest-utils(-nox)?$' "$PROFILE_DIR/packages.x86_64"; then
  echo "::error::VirtualBox guest package unexpectedly present in real-hardware build"
  exit 1
fi
for forbidden_pkg in hyprland waybar wofi swaybg swww swaync nwg-dock-hyprland hyprlock hypridle wlogout xdg-desktop-portal-hyprland; do
  if grep -qxF "$forbidden_pkg" "$PROFILE_DIR/packages.x86_64"; then
    echo "::error::Removed Hyprland package still in packages.x86_64: $forbidden_pkg"
    exit 1
  fi
done
for req_pkg in \
  plasma-meta plasma-desktop plasma-workspace kwin sddm sddm-kcm \
  konsole dolphin kate ark spectacle plasma-nm plasma-pa \
  plasma-systemmonitor powerdevil xdg-desktop-portal-kde qt6-wayland networkmanager \
  qt6-multimedia qt6-multimedia-ffmpeg intel-media-driver tela-circle-icon-theme-blue \
  wine-staging protontricks python-pyqt6 cava earlyoom pacman-contrib; do
  grep -qxF "$req_pkg" "$PROFILE_DIR/packages.x86_64"
done

bash -n "$PROFILE_DIR/profiledef.sh"
for script in "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-"*; do
  if head -n 1 "$script" | grep -q "python"; then
    python3 -m py_compile "$script"
  else
    bash -n "$script"
  fi
done
rm -rf "$PROFILE_DIR/airootfs/usr/local/bin/__pycache__"

test -f "$PROFILE_DIR/airootfs/usr/share/plasma/desktoptheme/Nordic/metadata.json"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/Nordic.colors"
test -d "$PROFILE_DIR/airootfs/usr/share/Kvantum/Nordic"
test -d "$PROFILE_DIR/airootfs/usr/share/aurorae/themes/Nordic"
test -d "$PROFILE_DIR/airootfs/usr/share/sddm/themes/Nordic"
test -d "$PROFILE_DIR/airootfs/usr/share/plasma/look-and-feel/Nordic"
test -f "$PROFILE_DIR/airootfs/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn/metadata.json"
test -f "$PROFILE_DIR/airootfs/usr/share/plasma/plasmoids/org.muddyblack.glassySystemMonitor/metadata.json"
test -d "$PROFILE_DIR/airootfs/usr/share/bluefire/monitors/kde-glassy-system-monitor"
test -n "$(find "$PROFILE_DIR/airootfs/usr/share/wallpapers/BlueFire" -maxdepth 1 -type f)"
test -f "$PROFILE_DIR/airootfs/etc/skel/.config/mimeapps.list"
test -f "$PROFILE_DIR/airootfs/etc/skel/.config/kwinrc"
test -f "$PROFILE_DIR/airootfs/etc/skel/.config/kdeglobals"
test -f "$PROFILE_DIR/airootfs/etc/skel/.config/plasmarc"
test -f "$PROFILE_DIR/airootfs/etc/skel/.config/kglobalshortcutsrc"
test -f "$PROFILE_DIR/airootfs/etc/skel/.config/konsolerc"
test -f "$PROFILE_DIR/airootfs/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc"
test -f "$PROFILE_DIR/airootfs/usr/share/konsole/BlueFire.profile"
test -f "$PROFILE_DIR/airootfs/usr/share/konsole/BlueFire.colorscheme"
grep -qxF "glideEnabled=true" "$PROFILE_DIR/airootfs/etc/skel/.config/kwinrc"
grep -qxF "magiclampEnabled=true" "$PROFILE_DIR/airootfs/etc/skel/.config/kwinrc"
grep -qxF "slideEnabled=true" "$PROFILE_DIR/airootfs/etc/skel/.config/kwinrc"
grep -qxF "overviewEnabled=true" "$PROFILE_DIR/airootfs/etc/skel/.config/kwinrc"
grep -qxF "LatencyPolicy=Low" "$PROFILE_DIR/airootfs/etc/skel/.config/kwinrc"
grep -qxF "Blur=true" "$PROFILE_DIR/airootfs/usr/share/konsole/BlueFire.colorscheme"
grep -qxF "Opacity=0.88" "$PROFILE_DIR/airootfs/usr/share/konsole/BlueFire.colorscheme"
grep -qxF "Theme=Tela-circle-blue-dark" "$PROFILE_DIR/airootfs/etc/skel/.config/kdeglobals"
grep -qxF "Current=" "$PROFILE_DIR/airootfs/etc/sddm.conf.d/theme.conf"
grep -qxF "DisplayServer=wayland" "$PROFILE_DIR/airootfs/etc/sddm.conf.d/10-wayland.conf"
grep -qxF "Session=/usr/share/wayland-sessions/plasma.desktop" "$PROFILE_DIR/airootfs/var/lib/sddm/state.conf"
test -L "$PROFILE_DIR/airootfs/etc/systemd/system/default.target"
test -L "$PROFILE_DIR/airootfs/etc/systemd/system/display-manager.service"
test -L "$PROFILE_DIR/airootfs/etc/systemd/system/systemd-time-wait-sync.service"
test -L "$PROFILE_DIR/airootfs/etc/systemd/system/plasmalogin.service"
test -L "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
test -f "$PROFILE_DIR/airootfs/etc/tmpfiles.d/bluefire-home.conf"
test -f "$PROFILE_DIR/airootfs/etc/sddm.conf.d/10-wayland.conf"
test -f "$PROFILE_DIR/airootfs/etc/systemd/system.conf.d/10-fast-stop.conf"
test -f "$PROFILE_DIR/airootfs/etc/sysctl.d/99-bluefire.conf"
test -f "$PROFILE_DIR/airootfs/etc/systemd/journald.conf.d/00-bluefire-ram.conf"
test -f "$PROFILE_DIR/airootfs/etc/xdg/baloorc"
test -x "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-logout"
test -x "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-power-menu"
test -x "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-gaming-setup.sh"
test -x "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-themes"
test -x "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-widgets"
test -f "$PROFILE_DIR/airootfs/usr/share/applications/bluefire-themes.desktop"
test -f "$PROFILE_DIR/airootfs/usr/share/applications/bluefire-widgets.desktop"
test -f "$PROFILE_DIR/airootfs/usr/share/icons/hicolor/scalable/apps/bluefire-themes.svg"
test -f "$PROFILE_DIR/airootfs/usr/share/icons/hicolor/scalable/apps/bluefire-widgets.svg"
test -d "$PROFILE_DIR/airootfs/usr/share/plasma/desktoptheme/NothingPlasmaDark"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/NothingPlasmaDark.colors"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/WhiteSurLiquidDark.colors"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/UtterlyNord.colors"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/GraphiteDark.colors"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/LeafDark.colors"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/CodenotchEdge.colors"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/MD3Pastel.colors"
test -f "$PROFILE_DIR/airootfs/usr/share/color-schemes/AylurPastel.colors"
test ! -e "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-theme-hub"
test ! -e "$PROFILE_DIR/airootfs/usr/local/bin/bluefire-hypr-init"
test ! -e "$PROFILE_DIR/airootfs/usr/share/wayland-sessions/bluefire-hyprland.desktop"
for d in bluefire-logout bluefire-power-menu bluefire-reboot bluefire-shutdown bluefire-gaming-setup; do
  test -f "$PROFILE_DIR/airootfs/usr/share/applications/${d}.desktop"
done
grep -qF "copytoram=n" "$PROFILE_DIR"/efiboot/loader/entries/*.conf
for icon in bluefire-control-center bluefire-glass-studio bluefire-wallpaper-hub bluefire-layout; do
  test -f "$PROFILE_DIR/airootfs/usr/share/icons/hicolor/scalable/apps/${icon}.svg"
done
echo "=== Validation passed ==="
