# Blue Fire OS (v0.4 — Customization Suite Edition)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.4** is a real-hardware daily-driver **Arch Linux (`archiso`)** live desktop distribution built around **KDE Plasma 6**, a dedicated **PyQt6 Customization Suite** with custom `#007AFF` SVG logos, **10 one-click live Plasma themes** (zero logout/reboot required), custom wallpapers + `.mp4`/`.webm` video lock screen/wallpapers, a live **3-mode taskbar layout switcher**, native Windows `.exe`/`.msi` Wine compatibility, gaming/performance tools, `cava`, `earlyoom`, and `zstd`-compressed builds.

## What's New in v0.4

- **Dedicated PyQt6 Customization Suite (Custom SVG Logos):**
  - **Blue Fire Control Center** ([bluefire-control-center](archiso/airootfs/usr/local/bin/bluefire-control-center)) — central dark dashboard linking Glass Studio, Wallpaper Hub, Theme Hub, Layout Switcher, App Hub, System Cleaner, and Liquid Glass Toggle.
  - **Blue Fire Glass Studio** ([bluefire-glass-studio](archiso/airootfs/usr/local/bin/bluefire-glass-studio)) — live KWin Blur Strength, Noise Strength, and active/inactive Window Opacity sliders, 4 one-click presets (**Clear Water**, **Frosted Ice**, **Deep Obsidian**, **Performance Mode**), and **Auto-Pause Blur in Fullscreen / On Battery**.
  - **Blue Fire Wallpaper Hub** ([bluefire-wallpaper-hub](archiso/airootfs/usr/local/bin/bluefire-wallpaper-hub)) — unified thumbnail grid for `/usr/share/wallpapers/BlueFire/` and `~/Pictures/Wallpapers/`, one-click **Set Desktop** / **Lock Screen** / **Both**, **Smart Video Wallpaper Reborn** playback/mute/speed controls, and **Import Media**.
  - **Blue Fire Theme Hub** ([bluefire-theme-hub](archiso/airootfs/usr/local/bin/bluefire-theme-hub)) — one-click live switcher across all **10 Plasma themes** with automatic config snapshots in `~/.config/bluefire/theme-backup/`, **Restore Blue Fire Default**, and **Import Custom Theme (.zip)**.
- **10 Pre-Installed KDE Plasma Themes:** WhiteSur KDE, Nordic KDE *(Default)*, Catppuccin KDE, Layan KDE, Orchis KDE, Colloid KDE, Darkly, Aritim Dark, Dracula KDE, and Utterly Nord Plasma.
- **Audio Visualizer & Memory Guard:** Added `cava` audio visualizer and `earlyoom` (`earlyoom.service` enabled via systemd) alongside `python-pyqt6`.
- **Custom Vector SVG Icons:** Hand-crafted `#007AFF` scalable icons in `/usr/share/icons/hicolor/scalable/apps/` for Control Center, Glass Studio, Wallpaper Hub, Theme Hub, and Layout Switcher.

## Inherited Core Platform (from v0.1–v0.3)

- **Base & Compression:** Arch Linux `releng` `archiso` profile with `[multilib]` enabled and `zstd` (`-Xcompression-level 15`) SquashFS compression for faster builds and live boot.
- **Desktop, Icons & Layout:** KDE Plasma 6 (`plasma-meta`), SDDM auto-login (`Current=Nordic`), **Nordic KDE** (`#007AFF` electric-blue accents), **Tela Circle Blue Dark** (`tela-circle-icon-theme-blue`), KWin blur, Automatic Night Light (`Mode=DarkLight`), 12 curated wallpapers in `/usr/share/wallpapers/BlueFire/`, **Smart Video Wallpaper Reborn**, and **Blue Fire Layout Switcher** ([bluefire-layout](archiso/airootfs/usr/local/bin/bluefire-layout) — **Windows 10** default, **Windows 11**, **macOS Dock**).
- **Windows `.exe` / `.msi` & Proton Compatibility:** `wine-staging`, `winetricks`, `wine-mono`, `wine-gecko`, `lib32-vkd3d`, `protontricks`, and Dolphin MIME associations (`mimeapps.list`) running `wine start /unix %f`.
- **Real-Hardware Drivers, Gaming & Daily Apps:** `mesa`, `lib32-mesa`, `vulkan-intel`, `vulkan-radeon`, `intel-media-driver`, `ntfs-3g`, `bluez`/`bluez-utils`, `power-profiles-daemon`, `zram-generator` (`ram / 2`, `zstd`), `firewalld`, `cups`, `print-manager`, `gamemode`, `lib32-gamemode`, `gamescope`, `mangohud`, `firefox` (enterprise uBlock Origin policy), `vlc`, `kdeconnect`, `okular`, `gwenview`, `filelight`, `partitionmanager`, `isoimagewriter`, `fastfetch`, `yt-dlp`, `ffmpeg`, `7zip`, `unrar`, `gst-plugins-{base,good,bad,ugly}`, `discover`, `flatpak`, `pipewire`/`wireplumber`, `networkmanager`.
- **CLI & Toggle Utilities:** [bluefire-apps](archiso/airootfs/usr/local/bin/bluefire-apps), [bluefire-clean](archiso/airootfs/usr/local/bin/bluefire-clean), and [bluefire-glass-toggle](archiso/airootfs/usr/local/bin/bluefire-glass-toggle).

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
