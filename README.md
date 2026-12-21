# Blue Fire OS (v0.2)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.2** is a real-hardware daily-driver **Arch Linux (`archiso`)** live desktop distribution built around **KDE Plasma 6**, the **Nordic KDE** visual suite (`#007AFF` electric-blue accents), Windows-familiar keyboard shortcuts, gaming/performance tools, and fast `zstd`-compressed builds.

## What's Included in v0.2

- **Base & Compression:** Arch Linux `releng` `archiso` profile with `[multilib]` enabled and `zstd` (`-Xcompression-level 15`) SquashFS compression for faster builds and live boot.
- **Desktop & Theme:** KDE Plasma 6 (`plasma-meta`), SDDM auto-login (`Current=Nordic`), **Nordic KDE** (Plasma desktop theme, color scheme, Kvantum, Aurorae window decorations, Look-and-Feel, Konsole scheme) with `#007AFF` electric-blue accents, centered floating bottom dock, KWin blur, and Automatic Night Light (`Mode=DarkLight`).
- **Real-Hardware Drivers, Power & Storage:** `mesa`, `lib32-mesa`, `vulkan-intel`, `vulkan-radeon`, `ntfs-3g`, `bluez`/`bluez-utils` (`bluetooth.service`), `power-profiles-daemon`, `zram-generator` (`ram / 2`, `zstd`), `firewalld`, `cups`, `print-manager`.
- **Gaming & Performance Stack:** `gamemode`, `lib32-gamemode`, `gamescope`, `mangohud`.
- **Daily-Driver Apps & Media:** `firefox` (enterprise policy auto-installing uBlock Origin and disabling sponsored new-tab shortcuts), `vlc`, `kdeconnect`, `okular`, `gwenview`, `filelight`, `partitionmanager`, `isoimagewriter`, `fastfetch` (custom Blue Fire OS profile), `yt-dlp`, `ffmpeg`, `7zip`, `unrar`, `gst-plugins-{base,good,bad,ugly}`, `discover`, `flatpak`, `pipewire`/`wireplumber`, `networkmanager`.
- **Custom Blue Fire OS Utilities:**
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
