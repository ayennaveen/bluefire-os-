# Blue Fire OS (v0.3)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.3** is a real-hardware daily-driver **Arch Linux (`archiso`)** live desktop distribution built around **KDE Plasma 6**, the **Nordic KDE** visual suite (`#007AFF` electric-blue accents), **Tela Circle Blue Dark** icons, a live 3-mode taskbar layout switcher, a curated wallpaper pack with `.mp4`/`.webm` video wallpaper & lock screen support, native Windows `.exe`/`.msi` Wine compatibility, Windows-familiar shortcuts, gaming/performance tools, and fast `zstd`-compressed builds.

## What's New in v0.3

- **Custom Blue Fire Wallpaper Pack:** 12 curated Linux/Arch wallpapers bundled in `/usr/share/wallpapers/BlueFire/`, automatically applied on first boot and selectable in KDE's Wallpaper Picker.
- **3-Mode Taskbar Layout Switcher (`bluefire-layout`):** Switch live without rebooting via **Blue Fire Layout Switcher** or `bluefire-layout --win10 | --win11 | --macos`:
  - **Windows 10 (Default on boot):** Full-width bottom taskbar with left-aligned Start menu and icons.
  - **Windows 11:** Floating full-width bottom taskbar with centered Start button and app icons.
  - **macOS (Dock):** Centered floating bottom dock.
- **Video Wallpaper & Lock Screen Support:** Pre-installed **Smart Video Wallpaper Reborn** (`luisbocanegra.smart.video.wallpaper.reborn`) backed by `qt6-multimedia`, `qt6-multimedia-ffmpeg`, and `intel-media-driver` so `.mp4`/`.webm` animated wallpapers work on both Desktop and Lock Screen.
- **Windows `.exe` / `.msi` & Proton Compatibility:** Pre-configured `wine-staging`, `winetricks`, `wine-mono`, `wine-gecko`, `lib32-vkd3d`, and `protontricks` with `.exe`/`.msi` MIME associations in `mimeapps.list` so double-clicking Windows installers in Dolphin launches `wine start /unix %f`.
- **Blue Windows-Style Icons:** Official `tela-circle-icon-theme-blue` (`Tela-circle-blue-dark`) set as the default KDE icon theme.

## Inherited Core Platform (from v0.2)

- **Base & Compression:** Arch Linux `releng` `archiso` profile with `[multilib]` enabled and `zstd` (`-Xcompression-level 15`) SquashFS compression for faster builds and live boot.
- **Desktop & Theme:** KDE Plasma 6 (`plasma-meta`), SDDM auto-login (`Current=Nordic`), **Nordic KDE** (Plasma desktop theme, color scheme, Kvantum, Aurorae window decorations, Look-and-Feel, Konsole scheme) with `#007AFF` electric-blue accents, KWin blur, and Automatic Night Light (`Mode=DarkLight`).
- **Real-Hardware Drivers, Power & Storage:** `mesa`, `lib32-mesa`, `vulkan-intel`, `vulkan-radeon`, `intel-media-driver`, `ntfs-3g`, `bluez`/`bluez-utils` (`bluetooth.service`), `power-profiles-daemon`, `zram-generator` (`ram / 2`, `zstd`), `firewalld`, `cups`, `print-manager`.
- **Gaming & Performance Stack:** `gamemode`, `lib32-gamemode`, `gamescope`, `mangohud`, `protontricks`.
- **Daily-Driver Apps & Media:** `firefox` (enterprise policy auto-installing uBlock Origin and disabling sponsored new-tab shortcuts), `vlc`, `kdeconnect`, `okular`, `gwenview`, `filelight`, `partitionmanager`, `isoimagewriter`, `fastfetch` (custom Blue Fire OS profile), `yt-dlp`, `ffmpeg`, `7zip`, `unrar`, `gst-plugins-{base,good,bad,ugly}`, `discover`, `flatpak`, `pipewire`/`wireplumber`, `networkmanager`.
- **Custom Blue Fire OS Utilities:**
  - **Blue Fire Layout Switcher** ([bluefire-layout](archiso/airootfs/usr/local/bin/bluefire-layout)) — switch live between Windows 10, Windows 11, and macOS Dock layouts.
  - **Toggle Liquid Glass** ([bluefire-glass-toggle](archiso/airootfs/usr/local/bin/bluefire-glass-toggle)) — toggle KWin blur effects ON/OFF with notifications.
  - **Blue Fire App Hub** ([bluefire-apps](archiso/airootfs/usr/local/bin/bluefire-apps)) — interactive Konsole installer for Flathub + Steam/Lutris/Bottles/ProtonUp-Qt, Blender + GPU compute, NVIDIA Open drivers, OnlyOffice/Obsidian, and daily utilities.
  - **Blue Fire System Cleaner** ([bluefire-clean](archiso/airootfs/usr/local/bin/bluefire-clean)) — clean pacman caches, orphan packages, old systemd journals, and unused Flatpak runtimes.

## Windows-Familiar Shortcuts

- `Meta+E` — Dolphin (File Manager)
- `Meta+D` — Show Desktop
- `Meta+V` — Klipper Clipboard History
- `Meta+Shift+S` — Spectacle Rectangular Screenshot
- `Ctrl+Shift+Esc` — Plasma System Monitor
- `Alt+Space` — KRunner (Spotlight-style search)
- `Meta+.` — Emoji Selector
- `Meta+Arrow` — Window snapping/tiling

## Live Credentials

- **Username:** `bluefire` (auto-logged in via SDDM into the `plasma` session)
- **Password:** `bluefire`
- **Privileges:** `sudo` access enabled (`wheel` + passwordless sudo in live session)

## Building the ISO

Every push to `main` (or manual run via **Actions → Build Blue Fire OS ISO → Run workflow**) builds `bluefire-os-*.iso` and `bluefire-os-*.iso.sha256` inside an `archlinux:latest` container and publishes both as the `bluefire-os-iso` artifact.
