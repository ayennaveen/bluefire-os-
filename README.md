# Blue Fire OS (v0.4.1 — Full Desktop Rice & Layout Swapper)

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS v0.4.1** is a real-hardware daily-driver **Arch Linux (`archiso`)** live desktop distribution built around **KDE Plasma 6**, a **Full Desktop Rice & Layout Swapper** powered by **6 real GitHub rice projects**, a dedicated **PyQt6 Customization Suite** with custom `#007AFF` SVG logos, custom wallpapers + `.mp4`/`.webm` video lock screen/wallpapers, native Windows `.exe`/`.msi` Wine compatibility, gaming/performance tools, `cava`, `earlyoom`, and `zstd`-compressed builds.

## What's New in v0.4.1

- **Full Desktop Rice & Layout Swapper (`bluefire-theme-hub`):**
  Replaced skin-only theme switching with a live **Full Desktop Rice Engine** reading complete profiles from `/usr/share/bluefire/rices/` (`profile.json` + `layout.js` + `kwinrc`) that rebuilds panels, top bars, Dynamic Islands, docks, widgets, slideshow mode, KWin blur/opacity, borders, colors, icons, and wallpapers **with zero logout or reboot** (plus automatic snapshots in `~/.config/bluefire/theme-backup/` and **Restore Blue Fire Default**):
  1. **Blue Fire Default (Windows 10):** Full-width bottom taskbar, left-aligned Start button, Nordic dark, `#007AFF`, `Tela-circle-blue-dark`.
  2. **Nothing OS Rice (`byteoverride/nothing-rice`):** Monochrome near-black + `#d71921` red accent, **top bar with centered Dynamic Island**, floating centered **bottom dock**, `NothingDots` window decorations, and **slideshow** wallpaper mode.
  3. **Hyprland Dynamic Island (`andreumassanet/impasto`):** Floating translucent **top Dynamic Island pill**, deep KWin blur, no bottom bar, and wallpaper **slideshow**.
  4. **Hyprland One-Pill Shell (`EnsixD/Panacea`):** Ultra-minimal single floating **top pill bar**, high transparency, and dockless workspace.
  5. **WhiteSur Liquid Glass (`vinceliuice/WhiteSur-kde`):** Translucent **macOS top menu bar** (`appmenu`) + centered **floating bottom dock** + frosted Liquid Glass blur.
  6. **Utterly Nord Rice (`HimDek/Utterly-Nord-Plasma`):** Floating **Nord top bar** + rounded floating **bottom dock** + Nord blur and transparency.
  7. **Catppuccin Mocha (`catppuccin/kde`):** Centered **floating pill bottom dock** + Catppuccin Mocha Blue palette and Aurorae borders.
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
