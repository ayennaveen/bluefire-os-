# Blue Fire OS (v0.4.2 — 5 Hyprland / Liquid Glass Projects, Glassy Monitor & Offline Builder)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.4.2** is a real-hardware daily-driver **Arch Linux (`archiso`)** live desktop distribution built around **KDE Plasma 6**, **5 visually distinct Hyprland / Liquid Glass desktop profiles**, **Glassy System Monitor**, a **PyQt6 Customization Suite** with custom `#007AFF` SVG logos, and an **offline/cached local ISO builder (`build-local.sh`)** alongside GitHub Actions CI.

## What's New in v0.4.2

- **5 Visually Distinct Hyprland / Liquid Glass Projects (`bluefire-theme-hub`):**
  Every profile completely transforms the workspace structure, bar/dock geometry, active borders, KWin blur, wallpaper mode, and color scheme **with zero logout or reboot** (with automatic backups in `~/.config/bluefire/theme-backup/` and **Restore Blue Fire Default**):
  1. **Blue Fire Default (Windows 10):** Full-width bottom taskbar, left-aligned Start button, Nordic dark, `#007AFF`, `Tela-circle-blue-dark`.
  2. **HyDE Core (`HyDE-Project/HyDE`):** Sharp multi-theme dark Arch aesthetic (`HyDECore`), compact top bar, crisp high-contrast window borders, terminal palette.
  3. **ML4W Daily (`mylinuxforwork/dotfiles`):** Spacious structured daily-driver layout with left utility sidebar (`left` vertical panel), top bar (`ML4WMaterial`), and adaptive colors.
  4. **End-4 Material 3 (`end-4/dots-hyprland`):** Futuristic Material Design 3 Quickshell feel (`End4Material3`) with floating translucent top pill bar, right sidebar rail, and fluid overview workspace.
  5. **Liquid Glass (`sudarshanmg/liquid-glass`):** Single centered bottom **capsule dock/launcher**, prismatic cyan-blue active borders (`LiquidGlassPrismatic`), and high-strength GLSL-style frosted glass blur.
  6. **Hydra Glass (`yogarajjuju/Hydra`):** OxygenOS 16-inspired liquid glass (`HydraOxygenGlass`) with floating top pill, live **Glassy System Monitor**, `cava` audio visualizer integration, bouncy physics, and desktop slideshow.
- **Liquid Glass System Monitor (`Muddyblack/kde-glassy-system-monitor`):**
  - Installed into `/usr/share/plasma/plasmoids/org.muddyblack.glassySystemMonitor` (plus Hyprland/Quickshell reference files under `/usr/share/bluefire/monitors/`).
  - Launchable or toggled directly on the desktop from **Blue Fire Control Center** (`Toggle Desktop`, `Preview`, and `Cava` buttons).
- **Offline & Cached Local ISO Builder ([build-local.sh](build-local.sh)):**
  - Builds Blue Fire OS v0.4.2 locally on **Linux Mint / Ubuntu** (via privileged `archlinux:latest` Docker container) or natively on Arch Linux.
  - Persists downloaded packages & cloned repos inside `./pkg-cache/` (or `$BLUEFIRE_PKG_CACHE`) so packages download **only once**, supports `--offline` rebuilds, and supports `--fast` (`zstd -Xcompression-level 1`) for rapid test iterations.
  - Outputs the `.iso` and `.sha256` into `./out/` and prints ready-to-run VirtualBox launch commands.
- **Dedicated PyQt6 Customization Suite (Custom `#007AFF` SVG Logos):**
  - **Blue Fire Control Center** ([bluefire-control-center](archiso/airootfs/usr/local/bin/bluefire-control-center))
  - **Blue Fire Glass Studio** ([bluefire-glass-studio](archiso/airootfs/usr/local/bin/bluefire-glass-studio))
  - **Blue Fire Wallpaper Hub** ([bluefire-wallpaper-hub](archiso/airootfs/usr/local/bin/bluefire-wallpaper-hub))
  - **Blue Fire Theme Hub** ([bluefire-theme-hub](archiso/airootfs/usr/local/bin/bluefire-theme-hub))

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
