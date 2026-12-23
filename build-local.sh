#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PKG_CACHE="${BLUEFIRE_PKG_CACHE:-$REPO_DIR/pkg-cache}"
OUT_DIR="${BLUEFIRE_OUT_DIR:-$REPO_DIR/out}"
FAST=0
OFFLINE=0
IN_CONTAINER="${BLUEFIRE_IN_CONTAINER:-0}"

usage() {
  cat <<'EOF'
Usage: ./build-local.sh [OPTIONS]

Build Blue Fire OS v0.4.2 ISO locally on Linux Mint (via Docker) or Arch Linux
using a persistent package & repository cache so packages only download once.

Options:
  --fast             Use zstd -Xcompression-level 1 for rapid test rebuilds
                     (default: level 15 for release-grade ISO compression)
  --offline          Build completely offline using cached packages and repos
  --cache-dir <dir>  Override cache directory (default: ./pkg-cache or $BLUEFIRE_PKG_CACHE)
  -h, --help         Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --fast)
      FAST=1
      shift
      ;;
    --offline)
      OFFLINE=1
      shift
      ;;
    --cache-dir)
      if [ "$#" -lt 2 ]; then
        echo "Error: --cache-dir requires a directory argument" >&2
        exit 1
      fi
      PKG_CACHE="$2"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

mkdir -p "$PKG_CACHE" "$PKG_CACHE/repos" "$OUT_DIR"
PKG_CACHE="$(cd -- "$PKG_CACHE" && pwd)"
OUT_DIR="$(cd -- "$OUT_DIR" && pwd)"
REPO_CACHE="$PKG_CACHE/repos"

# If running on Linux Mint / Ubuntu / non-Arch host without mkarchiso, launch privileged Arch container
if [ "$IN_CONTAINER" != "1" ] && ! command -v mkarchiso >/dev/null 2>&1; then
  if ! command -v docker >/dev/null 2>&1; then
    echo "Error: neither 'mkarchiso' nor 'docker' is installed." >&2
    echo "On Linux Mint / Ubuntu, install Docker first:" >&2
    echo "  sudo apt update && sudo apt install -y docker.io && sudo systemctl enable --now docker" >&2
    echo "  sudo usermod -aG docker \$USER" >&2
    exit 1
  fi

  DOCKER_CMD=(docker)
  if ! docker info >/dev/null 2>&1; then
    if command -v sudo >/dev/null 2>&1; then
      DOCKER_CMD=(sudo docker)
    else
      echo "Error: cannot access Docker daemon. Try adding your user to the 'docker' group or running with sudo." >&2
      exit 1
    fi
  fi

  echo ">>> Host does not have mkarchiso; launching privileged archlinux:latest container..."
  echo ">>> Persistent package cache: $PKG_CACHE"
  echo ">>> Output directory:         $OUT_DIR"

  CONTAINER_ARGS=()
  [ "$FAST" = "1" ] && CONTAINER_ARGS+=(--fast)
  [ "$OFFLINE" = "1" ] && CONTAINER_ARGS+=(--offline)

  if [ "$OFFLINE" = "1" ] && ! "${DOCKER_CMD[@]}" image inspect archlinux:latest >/dev/null 2>&1; then
    echo "Error: --offline specified, but 'archlinux:latest' Docker image is not cached locally yet." >&2
    echo "Run ./build-local.sh once with internet to populate the container image and cache." >&2
    exit 1
  fi

  exec "${DOCKER_CMD[@]}" run --rm --privileged \
    -e BLUEFIRE_IN_CONTAINER=1 \
    -e BLUEFIRE_FAST="$FAST" \
    -e BLUEFIRE_OFFLINE="$OFFLINE" \
    -e BLUEFIRE_PKG_CACHE=/var/cache/pacman/pkg \
    -e BLUEFIRE_REPO_CACHE=/var/cache/pacman/pkg/repos \
    -e BLUEFIRE_OUT_DIR=/src/out \
    -e HOST_UID="$(id -u)" \
    -e HOST_GID="$(id -g)" \
    -v "$REPO_DIR:/src" \
    -v "$PKG_CACHE:/var/cache/pacman/pkg" \
    -v "$OUT_DIR:/src/out" \
    -w /src \
    archlinux:latest \
    bash /src/build-local.sh "${CONTAINER_ARGS[@]}"
fi

if [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    exec sudo \
      BLUEFIRE_IN_CONTAINER="$IN_CONTAINER" \
      BLUEFIRE_FAST="$FAST" \
      BLUEFIRE_OFFLINE="$OFFLINE" \
      BLUEFIRE_PKG_CACHE="$PKG_CACHE" \
      BLUEFIRE_REPO_CACHE="$REPO_CACHE" \
      BLUEFIRE_OUT_DIR="$OUT_DIR" \
      bash "$REPO_DIR/build-local.sh" \
      $([ "$FAST" = "1" ] && echo "--fast") \
      $([ "$OFFLINE" = "1" ] && echo "--offline") \
      --cache-dir "$PKG_CACHE"
  else
    echo "Error: mkarchiso requires root privileges (run with sudo)." >&2
    exit 1
  fi
fi

setup_offline_pacman_conf() {
  local cache_dir="$1"
  local dest_conf="$2"
  shopt -s nullglob
  local pkgs=("$cache_dir"/*.pkg.tar.*)
  if [ "${#pkgs[@]}" -eq 0 ]; then
    echo "Error: no cached packages found in $cache_dir for --offline build." >&2
    exit 1
  fi

  local db_file="$cache_dir/bluefire-offline.db.tar.gz"
  local needs_db=0
  if [ ! -f "$db_file" ]; then
    needs_db=1
  elif [ -n "$(find "$cache_dir" -maxdepth 1 -name '*.pkg.tar.*' ! -name '*.sig' -newer "$db_file" -print -quit)" ]; then
    needs_db=1
  fi

  if [ "$needs_db" = "1" ]; then
    echo ">>> Indexing cached packages in $cache_dir for offline build..."
    rm -f "$cache_dir"/bluefire-offline.db* "$cache_dir"/bluefire-offline.files*
    local valid_pkgs=()
    for p in "$cache_dir"/*.pkg.tar.*; do
      case "$p" in
        *.sig) continue ;;
        *) valid_pkgs+=("$p") ;;
      esac
    done
    repo-add -n -R "$db_file" "${valid_pkgs[@]}"
  fi

  cat > "$dest_conf" <<EOF
[options]
HoldPkg     = pacman glibc
Architecture = x86_64
CacheDir    = ${cache_dir}/
CheckSpace
ParallelDownloads = 5
SigLevel    = Optional TrustAll
LocalFileSigLevel = Optional

[bluefire-offline]
SigLevel = Optional TrustAll
Server = file://${cache_dir}
EOF
}

if [ "$IN_CONTAINER" = "1" ]; then
  if [ "$OFFLINE" = "1" ]; then
    setup_offline_pacman_conf "$PKG_CACHE" /tmp/offline-host-pacman.conf
    pacman --config /tmp/offline-host-pacman.conf -Sy --noconfirm --needed archiso git python
  else
    pacman -Sy --noconfirm --needed archlinux-keyring
    pacman -Syu --noconfirm --needed archiso git python
  fi
fi

export BLUEFIRE_REPO_DIR="$REPO_DIR"
export BLUEFIRE_PROFILE_DIR="/tmp/bluefire-profile"
export BLUEFIRE_WORK_DIR="/tmp/work"
export BLUEFIRE_BUILD_LOGS="/tmp/build-logs"
export BLUEFIRE_REPO_CACHE="$REPO_CACHE"
export BLUEFIRE_OFFLINE="$OFFLINE"
export BLUEFIRE_FAST="$FAST"
export BLUEFIRE_PKG_CACHE="$PKG_CACHE"

bash "$REPO_DIR/scripts/prepare-profile.sh"

if [ "$OFFLINE" = "1" ]; then
  setup_offline_pacman_conf "$PKG_CACHE" "$BLUEFIRE_PROFILE_DIR/pacman.conf"
fi

mkdir -p "$OUT_DIR" "$BLUEFIRE_BUILD_LOGS"
rm -f "$OUT_DIR"/bluefire-os-*.iso "$OUT_DIR"/bluefire-os-*.iso.sha256

echo ">>> Running mkarchiso (zstd fast=$FAST, offline=$OFFLINE)..."
mkarchiso -v -w "$BLUEFIRE_WORK_DIR" -o "$OUT_DIR" "$BLUEFIRE_PROFILE_DIR" 2>&1 | tee "$BLUEFIRE_BUILD_LOGS/mkarchiso.log"

test -f "$BLUEFIRE_WORK_DIR/x86_64/airootfs/usr/share/applications/wine.desktop"
grep -qF 'Exec=wine start /unix %f' "$BLUEFIRE_WORK_DIR/x86_64/airootfs/usr/share/applications/wine.desktop"
test -f "$BLUEFIRE_WORK_DIR/x86_64/airootfs/usr/share/icons/Tela-circle-blue-dark/index.theme"
test -f "$BLUEFIRE_WORK_DIR/x86_64/airootfs/usr/share/icons/hicolor/index.theme"
test -f "$BLUEFIRE_WORK_DIR/x86_64/airootfs/usr/share/plasma/plasmoids/org.muddyblack.glassySystemMonitor/metadata.json"

rm -rf "$BLUEFIRE_WORK_DIR"

shopt -s nullglob
ISOS=("$OUT_DIR"/bluefire-os-*.iso)
if [ "${#ISOS[@]}" -eq 0 ]; then
  echo "Error: No ISO generated in $OUT_DIR" >&2
  exit 1
fi

ISO_FILE="${ISOS[0]}"
ISO_BASENAME="$(basename "$ISO_FILE")"
(
  cd "$OUT_DIR"
  sha256sum "$ISO_BASENAME" > "${ISO_BASENAME}.sha256"
)

if [ -n "${HOST_UID:-}" ] && [ -n "${HOST_GID:-}" ]; then
  chown -R "${HOST_UID}:${HOST_GID}" "$OUT_DIR" "$PKG_CACHE" 2>/dev/null || true
fi

echo ""
echo "===================================================================="
echo " Blue Fire OS v0.4.2 Local Build Complete!"
echo " ISO:    $OUT_DIR/$ISO_BASENAME"
echo " SHA256: $(cat "$OUT_DIR/${ISO_BASENAME}.sha256")"
echo " Cache:  $PKG_CACHE"
echo "===================================================================="
echo " Launch in VirtualBox:"
echo "   VBoxManage controlvm \"Blue Fire OS\" poweroff 2>/dev/null || true"
echo "   VBoxManage storageattach \"Blue Fire OS\" --storagectl \"IDE\" --port 0 --device 0 --type dvddrive --medium \"$OUT_DIR/$ISO_BASENAME\""
echo "   VBoxManage startvm \"Blue Fire OS\" --type gui"
echo "===================================================================="
