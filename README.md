# Blue Fire OS

[![Build Blue Fire OS ISO](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml/badge.svg)](https://github.com/ayennaveen/bluefire-os-/actions/workflows/build-arch-iso.yml)

**Blue Fire OS** is an Arch Linux (`archiso`) live desktop distribution featuring KDE Plasma, automated live desktop login, core everyday apps, VirtualBox guest integration, and a built-in **Toggle Liquid Glass** blur/performance mode switcher.

## What's Included

- **Base:** Arch Linux `releng` `archiso` profile (`archiso/`)
- **Desktop:** KDE Plasma (`plasma-meta`, `sddm`, `konsole`, `dolphin`, `kate`, `ark`, `spectacle`)
- **Apps & Media:** `firefox`, `vlc`, `pipewire`, `pipewire-pulse`, `wireplumber`, `networkmanager`
- **VirtualBox Ready:** `virtualbox-guest-utils` (`vboxservice.service` enabled) and `mesa`
- **Custom Tools:**
  - **Toggle Liquid Glass** ([bluefire-glass-toggle](archiso/airootfs/usr/local/bin/bluefire-glass-toggle) & desktop entry) — toggles KWin blur effects between Liquid Glass and Performance Mode from the application menu.

## Live Credentials

- **Username:** `bluefire` (auto-logged in via SDDM into the `plasma` session)
- **Password:** `bluefire`
- **Privileges:** `sudo` access enabled (`wheel` + passwordless sudo in live session)

## Building the ISO

Every push to `main` (or manual trigger via **Actions → Build Blue Fire OS ISO → Run workflow**) builds a bootable `bluefire-os-*.iso` inside an `archlinux:latest` container using `mkarchiso` and publishes it as the `bluefire-os-iso` workflow artifact.

### Building Locally on Arch Linux

```bash
sudo pacman -S --needed archiso
cp -r /usr/share/archiso/configs/releng /tmp/bluefire-profile
cat archiso/packages.add >> /tmp/bluefire-profile/packages.x86_64
cp -a archiso/airootfs/. /tmp/bluefire-profile/airootfs/
sudo mkarchiso -v -w /tmp/work -o out /tmp/bluefire-profile
```
