# Blue Fire OS v0.6 (KDE Plasma 6 Edition)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.6** is a clean, lightweight, real-hardware daily-driver **Arch Linux (`archiso`)** live desktop distribution powered exclusively by **KDE Plasma 6 (Wayland)** for maximum stability, simplicity, and smaller ISO size.

## What's New in v0.6

- **Pure KDE Plasma 6 (Wayland) — Hyprland Completely Removed:**
  - Removed `hyprland`, `waybar`, `wofi`, `rofi`, `kitty`, `swaync`, `swaybg`, `awww`, `hyprpaper`, `hyprlock`, `wl-clipboard`, `cliphist`, `brightnessctl`, `pamixer`, `playerctl`, `grim`, `slurp`, `xdg-desktop-portal-hyprland`, `qt5-wayland`, `hyprbars` CI compilation, `bluefire-theme-hub`, and all cloned Hyprland rice repos.
  - Complete KDE Plasma 6 stack: `plasma-meta`, `plasma-desktop`, `plasma-workspace`, `kwin`, `sddm`, `sddm-kcm`, `konsole`, `dolphin`, `kate`, `ark`, `spectacle`, `plasma-nm`, `plasma-pa`, `plasma-systemmonitor`, `powerdevil`, `xdg-desktop-portal-kde`, `qt6-wayland`, and `networkmanager`.
- **Clean SDDM Wayland Greeter & Fast Offline Boot/Logout:**
  - SDDM runs `kwin_wayland` (`10-wayland.conf`) with **`plasma.desktop`** as the sole Wayland session and default selection (`/var/lib/sddm/state.conf`).
  - `systemd-time-wait-sync.service` and `plasmalogin.service` are disabled/masked to prevent offline hangs or display-manager conflicts.
  - `/etc/systemd/system.conf.d/10-fast-stop.conf` enforces `DefaultTimeoutStopSec=5s` and `DefaultTimeoutStartSec=15s`.
  - [bluefire-logout](archiso/airootfs/usr/local/bin/bluefire-logout) and [bluefire-power-menu](archiso/airootfs/usr/local/bin/bluefire-power-menu) provide clean KDE Plasma 6 logout, lock (`loginctl lock-session`), reboot, and shutdown.
- **1-Click Gaming & GPU Driver Setup (0 MB ISO Bloat):**
  - Search **Blue Fire Gaming & Driver Setup** in the KDE Start Menu ([bluefire-gaming-setup.desktop](archiso/airootfs/usr/share/applications/bluefire-gaming-setup.desktop) → runs [bluefire-gaming-setup.sh](archiso/airootfs/usr/local/bin/bluefire-gaming-setup.sh) inside `konsole`).
  - Auto-detects NVIDIA vs. Intel/AMD GPUs, enables `[multilib]`, installs Vulkan/Lutris/GameMode drivers, and runs `pacman -Sc --noconfirm` to protect 20 GB partitions.

## Core Desktop & Apps

- **Theme, Icons & Wallpapers:** **Nordic KDE** (`#007AFF` blue accent), **Tela Circle Blue Dark**, KWin blur, Automatic Night Light, **13 curated wallpapers** in `/usr/share/wallpapers/BlueFire/`, **Smart Video Wallpaper Reborn**, and **Glassy System Monitor**.
- **Blue Fire Customization Tools:**
  - [bluefire-control-center](archiso/airootfs/usr/local/bin/bluefire-control-center) — unified dashboard
  - [bluefire-glass-studio](archiso/airootfs/usr/local/bin/bluefire-glass-studio) & [bluefire-glass-toggle](archiso/airootfs/usr/local/bin/bluefire-glass-toggle) — KWin blur & opacity controls
  - [bluefire-wallpaper-hub](archiso/airootfs/usr/local/bin/bluefire-wallpaper-hub) — image & `.mp4`/`.webm` desktop/lock-screen wallpaper picker
  - [bluefire-layout](archiso/airootfs/usr/local/bin/bluefire-layout) — live taskbar switcher (**Windows 10**, **Windows 11**, **macOS Dock**)
  - [bluefire-clean](archiso/airootfs/usr/local/bin/bluefire-clean) & [bluefire-apps](archiso/airootfs/usr/local/bin/bluefire-apps) — one-click RAM/cache cleaner & app installer
- **Windows `.exe` / `.msi` Compatibility:** `wine-staging`, `winetricks`, `wine-mono`, `wine-gecko`, `lib32-vkd3d`, `protontricks`, and Dolphin MIME associations (`mimeapps.list`).
- **Base & Performance:** Arch Linux `releng` `archiso` profile with `[multilib]`, `zstd -15` SquashFS compression, `copytoram=n`, `zram-generator` (`ram / 2`, `zstd`), `earlyoom`, `cava`, `firefox` (uBlock Origin policy), `vlc`, `kdeconnect`, `okular`, `gwenview`, `filelight`, `partitionmanager`, `isoimagewriter`, `fastfetch`, `yt-dlp`, `ffmpeg`, `7zip`, `unrar`, `discover`, `flatpak`, `pipewire`/`wireplumber`.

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

- **Username:** `bluefire` (select **Plasma (Wayland)** at the SDDM login screen)
- **Password:** `bluefire`
- **Privileges:** `sudo` access enabled (`wheel` + passwordless sudo in live session)

## Building the ISO

Every push to `main` (or manual run via **Actions → Build Blue Fire OS ISO → Run workflow**) builds `bluefire-os-*.iso` and `bluefire-os-*.iso.sha256` inside an `archlinux:latest` container and publishes both as the `bluefire-os-iso` artifact.
