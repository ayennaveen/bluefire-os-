# Blue Fire OS (v0.5.2 — Hyprland-First Edition)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.5.2** is a real-hardware daily-driver **Arch Linux (`archiso`)** desktop distribution booting to the SDDM Wayland (`kwin_wayland`) greeter so you can choose **Blue Fire Hyprland** (default) or **KDE Plasma 6**, featuring **13 completely separate live-switchable rice profiles**, a **5-level Global Display & UI Scale selector**, **native cloned wallpaper switchers**, interactive Waybar Wi-Fi / Calendar / Power / Window Controls, and a **1-Click Gaming & GPU Driver Setup** with zero ISO bloat.

## What's New in v0.5.2

- **Instant Logout, Zero Offline Hangs & SDDM Wayland Greeter:**
  - `systemd-time-wait-sync.service` is disabled and masked so offline logins, logouts, shutdowns, and Hyprland ↔ KDE Plasma 6 switches never stall.
  - `/etc/systemd/system.conf.d/10-fast-stop.conf` sets `DefaultTimeoutStopSec=5s` and `DefaultTimeoutStartSec=15s`.
  - SDDM runs `kwin_wayland` (`10-wayland.conf`), and `bluefire-logout` cleanly terminates session helpers (`waybar`, `swaybg`, `swww-daemon`, `awww-daemon`, `swaync`, `bluefire-slideshow`) before exiting.
- **Clean Single Waybar with Dark Wi-Fi Menu, Native Calendars & Power Everywhere:**
  - Strict single-instance `waybar` launch (`flock` + `.done` + `pkill -9 -x waybar`).
  - **Dark Wi-Fi Menu (`network`):** Left-click opens [bluefire-wifi-menu](archiso/airootfs/usr/local/bin/bluefire-wifi-menu) (dark Wofi + `nmcli` picker with signal bars, connected checkmark, password prompt, rescan & toggle); right-click toggles Wi-Fi radio.
  - **Clean Bars (No Window Dots):** Removed circular red/yellow/green window control buttons from every Waybar config; use native titlebars or `Alt+F4` / `Super+C` / `Super+N`.
  - **Centered Theme Hub:** [bluefire-theme-hub](archiso/airootfs/usr/local/bin/bluefire-theme-hub) floats centered at `85% × 85%` in Hyprland with responsive layout so controls never clip at `0.85x–1.5x`.
  - **KDE Plasma 6 Switching:** Explicitly masks `plasmalogin.service` (preventing conflicts with SDDM on Plasma 6.8), verifies `startplasma-wayland` / `kwin_wayland` inside the ISO chroot, and cleans up Hyprland helpers in [bluefire-session-switch](archiso/airootfs/usr/local/bin/bluefire-session-switch) with SDDM `state.conf` pre-selection.
  - **Native Cloned Rice Styles:** Each cloned GitHub theme (**HyDE**, **ML4W Glass**, **End-4 Material 3**, **Liquid Glass**, **Hydra**) uses its own native Waybar layout, CSS, colors, modules, and built-in Waybar calendar tooltips.
- **13 Separate Rice Profiles & Native Wallpaper Switchers ([bluefire-theme-hub](archiso/airootfs/usr/local/bin/bluefire-theme-hub)):**
  - Each profile under `usr/share/bluefire/rices/<id>/` ships its own **separate** `waybar.jsonc`, `waybar.css`, `theme.lua`, `profile.json`, and unique paired wallpaper — including **Ink & Paper Rice**, **Deep Ocean / Nord Split**, **Retro Amber / Gruvbox Powerline**, **macOS Tahoe Liquid Glass**, **iOS Dynamic Island Minimal**, **Blue Fire Default**, **Tokyo Night Storm**, **Everforest Calm**, **HyDE Core**, **ML4W Daily**, **End-4 Material 3**, **Liquid Glass Capsule**, and **Hydra Oxygen Glass**.
  - `Super+W` and the Waybar wallpaper button invoke [bluefire-wallpaper-switcher](archiso/airootfs/usr/local/bin/bluefire-wallpaper-switcher) (native cloned repo scripts first, universal Wofi/Rofi picker fallback across preserved repo wallpapers, right-click for 60s slideshow).
- **5-Level Global Display & UI Scale (Windows 11–Style Fit):**
  - Inside **Blue Fire Theme Hub** (or `bluefire-theme-hub --scale <xs|sm|md|lg|xl>`): **Extra Small (0.85x)**, **Small (0.95x)**, **Medium / Fit (1.0x default)**, **Large (1.25x)**, and **Extra Large (1.5x)**.
  - Persists to `~/.config/hypr/scale.lua`, `~/.config/bluefire/ui-scale.json`, and `~/.config/bluefire/env.sh`, while updating Waybar, Wofi, Kitty (`kitty @ set-font-size`), and GTK `text-scaling-factor` live.
- **1-Click Searchable Gaming & GPU Driver Setup (0 MB ISO Bloat):**
  - [bluefire-gaming-setup.sh](archiso/airootfs/usr/local/bin/bluefire-gaming-setup.sh) (`Blue Fire Gaming & Driver Setup` in Wofi) auto-detects NVIDIA / AMD / Intel GPUs, enables `[multilib]`, installs `nvidia-open` or Mesa/Vulkan + `lutris` + `gamemode` + `lib32-gamemode`, and cleans pacman cache (`pacman -Sc --noconfirm`) to protect 20 GB partitions.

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

- **Username:** `bluefire` (select **Blue Fire Hyprland** or **Plasma (Wayland)** at the SDDM login screen)
- **Password:** `bluefire`
- **Privileges:** `sudo` access enabled (`wheel` + passwordless sudo in live session)

## Building the ISO

Every push to `main` (or manual run via **Actions → Build Blue Fire OS ISO → Run workflow**) builds `bluefire-os-*.iso` and `bluefire-os-*.iso.sha256` inside an `archlinux:latest` container and publishes both as the `bluefire-os-iso` artifact.
