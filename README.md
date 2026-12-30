# Blue Fire OS v0.6.3 (KDE Plasma 6 Edition)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.6.3** is a sleek, lightweight, real-hardware daily-driver **Arch Linux (`archiso`)** live desktop distribution powered exclusively by **KDE Plasma 6 (Wayland)** with **9 distinct themes & visible desktop widgets**, a **1-click Add / Manage Widgets tool**, a **5-level persistent UI & Display Size Selector**, **Krema macOS parabolic-zoom dock support**, snappy KWin animations, and 1-click GPU/gaming setup.

## What's New in v0.6.3

- **Visible Desktop Widgets on Every Theme + 1-Click Widget Manager ([bluefire-widgets](archiso/airootfs/usr/local/bin/bluefire-widgets)):**
  - Every theme places curated, non-overlapping desktop widgets (Clock, CPU/RAM/Net/Disk gauges, Media Player, Calendar, Weather, Quick Apps, Power Options, Glassy System Monitor).
  - **"Add / Manage Widgets"** button directly inside **Blue Fire Themes** and **Blue Fire Control Center**.
- **5-Level Persistent UI & Display Size Selector (`bluefire-themes` & Top Bar Icon):**
  - `0.85x XS`, `0.95x SM`, `1.0x Fit` (default), `1.25x LG`, `1.5x XL` — applies live via `kscreen-doctor`, scales Plasma panel heights/icon spacing, KDE fonts & Konsole font size, and persists across reboots (`~/.config/autostart/bluefire-scale-restore.desktop`).
- **macOS Dock Parabolic Hover Magnification (`isac322/krema`):**
  - Built in GitHub Actions (fault-tolerant) with clean fallback to the centered translucent Plasma floating dock; enabled on **macOS Liquid Glass (WhiteSur)** and **Aylur Pastel Rice**.
- **3 New Inspired Themes (9 Total):**
  - **Codenotch Edge** (`vinzdg/codenotch` inspired) — slim dark top bar + right-edge black notch panel with circular CPU/RAM/Battery/Net gauges + Glassy System Monitor.
  - **MD3 Pastel Dashboard** (`runixe786/MD3-Windows` inspired) — floating bottom pill taskbar + rounded dashboard card widgets (Clock, Quick Apps, Power, Media, Weather, CPU/RAM).
  - **Aylur Pastel Rice** (`Aylur/dotfiles` `gnome43` inspired) — lavender/blue rounded top bar, magnifying bottom dock, left Calendar & Media widgets, and corner Analog Clock.

## What's New in v0.6.2

- **Blue Fire Themes — 1-Click KDE Plasma 6 Theme Switcher ([bluefire-themes](archiso/airootfs/usr/local/bin/bluefire-themes)):**
  Pinned to the floating dock & inside **Blue Fire Control Center** (zero logout, zero reboot):
  1. **Nothing OS** (`Contraill/Nothing-Kde-Theme`) — monochrome near-black glass + `#d71921` red accent + Nothing wallpaper
  2. **macOS Liquid Glass** (`vinceliuice/WhiteSur-kde`) — `WhiteSurLiquid-dark`, Kvantum glass, Aurorae borders & macOS wallpaper
  3. **Frosted Arctic Blur** (`HimDek/Utterly-Nord-Plasma`) — `UtterlyNord` palette, `Utterly-Nord` Kvantum & Konsole scheme
  4. **Graphite Minimal** (`vinceliuice/Graphite-kde-theme`) — `Graphite-dark` charcoal/silver, rounded Aurorae & Kvantum
  5. **Leaf KDE** (`qewer33/leaf-kde`) — forest-green `Leaf` desktop theme, `leaf-dark` Aurorae & `Leaf Dark` Konsole
  - Plus **Blue Fire Default** (Breeze Dark + `#38bdf8` cyan accent) anytime via **Restore Default**.

## What's New in v0.6.1

- **Snappy KWin Smooth & Hyprland-Style Animations (`kwinrc`):**
  - OpenGL / `GLCore=true`, `AnimationSpeed=3`, `LatencyPolicy=Low`, `AnimationDurationFactor=0.75`.
  - Enabled effects: **Slide** (4 virtual desktops), **Glide** (`220ms`), **Magic Lamp** (`200ms` minimize), **Blur** + **Contrast**, **Fade**, **Maximize**, **Window Aperture**, and **Overview** (`Meta+W` / `Meta+Tab`); **Wobbly Windows** disabled for a clean modern look.
  - Centered window placement with `BorderlessMaximizedWindows=false`.
- **Modern Floating Dock + Translucent Top Bar Layout:**
  - **Floating Bottom Dock (`54px`, `fit`, centered):** Application Launcher, Dolphin, Konsole, System Settings, Blue Fire Gaming & Driver Setup, Blue Fire Control Center, and Firefox.
  - **Slim Floating Top Status Bar (`32px`, translucent):** Workspaces Pager (4 desktops), Active Window switcher, Clock/Calendar, System Tray (Wi-Fi, Audio, Battery), and Power/Logout.
  - **Breeze Dark + `#38bdf8` Blue Fire Accent + Translucent Blurred Konsole** (`BlueFire.profile`, `Blur=true`, `Opacity=0.88`, `JetBrainsMono Nerd Font`).
- **Hyprland-Style & Windows-Familiar Shortcuts (`kglobalshortcutsrc`):**
  - `Meta+Return` — Konsole
  - `Meta+E` — Dolphin (File Manager)
  - `Meta+Q` / `Alt+F4` — Close Window
  - `Meta+Space` / `Alt+Space` — KRunner Search (`Meta` tap opens Application Launcher)
  - `Meta+W` / `Meta+Tab` — Desktop Overview (all windows & workspaces)
  - `Meta+1..4` — Switch Virtual Desktop 1..4 (smooth KWin Slide animation)
  - `Meta+D` — Show Desktop · `Meta+V` — Clipboard History · `Meta+Shift+S` — Screenshot · `Ctrl+Shift+Esc` — System Monitor · `Meta+.` — Emoji Selector

## Core Platform (v0.6)

- **Pure KDE Plasma 6 (Wayland):** `hyprland`, `waybar`, `wofi`, `rofi`, `kitty`, `swaync`, `swaybg`, `awww`, `hyprpaper`, `hyprlock`, `bluefire-theme-hub`, and cloned Hyprland rices are completely removed. Only `plasma.desktop` exists in `/usr/share/wayland-sessions/`.
- **Clean SDDM Wayland Greeter & Zero Offline Hangs:** `sddm` (`kwin_wayland` greeter) + `NetworkManager` enabled; `systemd-time-wait-sync.service` and `plasmalogin.service` masked; `/etc/systemd/system.conf.d/10-fast-stop.conf` (`DefaultTimeoutStopSec=5s`, `DefaultTimeoutStartSec=15s`).
- **1-Click Gaming & GPU Driver Setup (0 MB ISO Bloat):** Search **Blue Fire Gaming & Driver Setup** in the Start Menu (`konsole -e /usr/local/bin/bluefire-gaming-setup.sh`) — auto-detects NVIDIA vs. Intel/AMD, enables `[multilib]`, installs Vulkan/Lutris/GameMode, and runs `pacman -Sc --noconfirm` for 20 GB partition safety.
- **Blue Fire Tools & Media:** `bluefire-control-center`, `bluefire-glass-studio`, `bluefire-glass-toggle`, `bluefire-wallpaper-hub` (+ Smart Video Wallpaper Reborn), `bluefire-layout`, `bluefire-clean`, `bluefire-apps`, `bluefire-logout`, `bluefire-power-menu`, **Tela Circle Blue Dark** icons, **Glassy System Monitor**, **13 curated wallpapers**, **Wine/Proton** `.exe`/`.msi` support, **ZRAM** (`zstd`), **`earlyoom`**, **`cava`**, and **`zstd -15`** SquashFS (`copytoram=n`).

## Live Credentials

- **Username:** `bluefire` (select **Plasma (Wayland)** at the SDDM login screen)
- **Password:** `bluefire`
- **Privileges:** `sudo` access enabled (`wheel` + passwordless sudo in live session)

## Building the ISO

Every push to `main` (or manual run via **Actions → Build Blue Fire OS ISO → Run workflow**) builds `bluefire-os-*.iso` and `bluefire-os-*.iso.sha256` inside an `archlinux:latest` container and publishes both as the `bluefire-os-iso` artifact.
