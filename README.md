# Blue Fire OS (v0.5 — Hyprland-First Edition)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.5** is a real-hardware daily-driver **Arch Linux (`archiso`)** desktop distribution booting by default into **Hyprland Wayland** (with one-click switching to **KDE Plasma 6**), featuring **10 live-switchable rice profiles** (including **macOS Tahoe**, **iOS Dynamic Island**, **Tokyo Night**, **Everforest**, and **5 Hyprland Liquid Glass rices**), bug-free `Ctrl+C`/`Ctrl+V` terminal support (`kitty` + `wl-clipboard`), a **One-Click RAM & Cache Cleaner**, and offline/cached local builds via [build-local.sh](build-local.sh).

## What's New in v0.5

- **Hyprland-First Default Session + One-Click KDE Plasma Switcher:**
  - SDDM auto-logs into **Hyprland** (`Session=hyprland.desktop`) with Waybar, Rofi, Kitty, SwayNC, `awww` (animated wallpapers), `hyprlock`, `xdg-desktop-portal-hyprland`, and automatic `WLR_NO_HARDWARE_CURSORS=1` VM cursor fallback.
  - **KDE Plasma 6** remains fully installed — switch anytime from SDDM or with one click via **Switch to KDE Plasma / Switch to Hyprland** in **Blue Fire Control Center** (`bluefire-session-switch`).
- **10 Live Themes (< 1s Reload in Hyprland + Plasma Fallback) in `bluefire-theme-hub`:**
  Added 4 new themes on top of the v0.4.2 rices:
  1. **Blue Fire Default:** Bottom taskbar, Nordic dark, `#007AFF`.
  2. **macOS Tahoe Liquid Glass (`macos-tahoe`):** Dual translucent macOS top bar + centered bottom dock, frosted glass blur, `#007AFF` accents.
  3. **iOS Dynamic Island Minimal (`ios-pill`):** Centered floating top Dynamic Island pill, `22px` rounding, bouncy frosted glass animations.
  4. **Tokyo Night Storm (`tokyo-night`):** Deep indigo/violet `#24283b` palette, compact top bar, subtle neon borders.
  5. **Everforest Calm (`everforest-calm`):** Warm eye-comfort dark sage-green `#2d353b` / `#a7c080` palette with soft contrast.
  6. **HyDE Core**, **ML4W Daily**, **End-4 Material 3**, **Liquid Glass Capsule**, and **Hydra Oxygen Glass**.
- **Bug-Free `Ctrl+C` & `Ctrl+V` in `kitty` Terminal:**
  - `Ctrl+C` maps to `copy_or_interrupt` (copies when text is selected, sends normal `SIGINT` when nothing is selected).
  - `Ctrl+V` pastes cleanly from clipboard (`paste_from_clipboard`), backed by `wl-clipboard` and `cliphist`.
- **Upgraded One-Click RAM & Cache Cleaner ([bluefire-clean](archiso/airootfs/usr/local/bin/bluefire-clean)):**
  - PyQt6 GUI + `--cli` mode that safely drops RAM pagecache/dentries/inodes (`/proc/sys/vm/drop_caches`), trims pacman caches (`paccache -rk1`), clears thumbnails/browser temp caches/Trash, vacuums systemd journals (`--vacuum-time=3d`), and displays exact **before vs. after RAM freed & disk space freed**.

## Inherited Core Platform (from v0.1–v0.4)

- **Base & Compression:** Arch Linux `releng` `archiso` profile with `[multilib]` enabled and `zstd` (`-Xcompression-level 15`) SquashFS compression, plus `cava`, `earlyoom` (`earlyoom.service`), and `python-pyqt6`.
- **Desktop, Icons & Layout:** KDE Plasma 6 (`plasma-meta`), SDDM auto-login (`Current=Nordic`), **Nordic KDE** (`#007AFF`), **Tela Circle Blue Dark** (`tela-circle-icon-theme-blue`), KWin blur, Automatic Night Light (`Mode=DarkLight`), 12 curated wallpapers in `/usr/share/wallpapers/BlueFire/`, **Smart Video Wallpaper Reborn**, and **Blue Fire Layout Switcher** ([bluefire-layout](archiso/airootfs/usr/local/bin/bluefire-layout) — **Windows 10** default, **Windows 11**, **macOS Dock**).
- **Windows `.exe` / `.msi` & Proton Compatibility:** `wine-staging`, `winetricks`, `wine-mono`, `wine-gecko`, `lib32-vkd3d`, `protontricks`, and Dolphin MIME associations (`mimeapps.list`) running `wine start /unix %f`.
- **Real-Hardware Drivers, Gaming & Daily Apps:** `mesa`, `lib32-mesa`, `vulkan-intel`, `vulkan-radeon`, `intel-media-driver`, `ntfs-3g`, `bluez`/`bluez-utils`, `power-profiles-daemon`, `zram-generator` (`ram / 2`, `zstd`), `firewalld`, `cups`, `print-manager`, `gamemode`, `lib32-gamemode`, `gamescope`, `mangohud`, `firefox` (uBlock Origin policy), `vlc`, `kdeconnect`, `okular`, `gwenview`, `filelight`, `partitionmanager`, `isoimagewriter`, `fastfetch`, `yt-dlp`, `ffmpeg`, `7zip`, `unrar`, `gst-plugins-{base,good,bad,ugly}`, `discover`, `flatpak`, `pipewire`/`wireplumber`, `networkmanager`.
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
