#!/usr/bin/env bash
# build.sh — Build AcreetionOS-Plasma ISO
# NOTE: deliberately no 'set -e' — mkarchiso can exit non-zero after a valid ISO.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-${SCRIPT_DIR}/ISO}"
cd "$SCRIPT_DIR" || exit 1
echo "  :: AcreetionOS-Plasma — Building ISO"
echo "  :: Output: ${OUTPUT_DIR}"
if [ -f ./generate-build-info.sh ]; then ./generate-build-info.sh; fi

# ── Build acreetionos-calamares-config package ────────────────────────────
echo "  :: Building acreetionos-calamares-config package..."
if [ -d ./calamares-config ]; then
  # --config ./makepkg.conf: pin the optimization level to the one LCOS builds
  # at (meson --buildtype=release = -O3, -Dstrip=true) instead of whatever
  # makepkg falls back to on the build host. The calamares-config package is
  # arch=any data today, but the profile is what compiles anything we add
  # later, and CI (archlinux:latest) has no tuned /etc/makepkg.conf.
  ( cd ./calamares-config && makepkg --config "${SCRIPT_DIR}/makepkg.conf" --noconfirm -Cf ) || true
  # Copy the built package into airootfs/root/ so customize_airootfs.sh and
  # calamares.sh can install it offline (pacman -U, no repo needed).
  mkdir -p ./airootfs/root
  rm -f ./airootfs/root/acreetionos-calamares-config-*.pkg.tar.zst
  cp -f ./calamares-config/acreetionos-calamares-config-*.pkg.tar.zst ./airootfs/root/ 2>/dev/null || true
  echo "  :: Package copied to airootfs/root/"
else
  echo "  ! calamares-config/ not found — skipping package build"
fi

echo "  :: Cleaning workspace..."
./refresh.sh -j 2>/dev/null || true
echo "  :: Running mkarchiso..."
mkdir -p "${OUTPUT_DIR}"
./mkarchiso.sh || true
FOUND_ISO=$(find "${OUTPUT_DIR}" -name "AcreetionOS-Plasma*.iso" -type f 2>/dev/null | head -1 || true)
if [ -n "$FOUND_ISO" ]; then
  echo "  ✓ ISO: $FOUND_ISO"
  ls -lh "$FOUND_ISO" 2>/dev/null || true
else
  echo "  ! No ISO found in ${OUTPUT_DIR} — checking out/"
  ls -lh out/ 2>/dev/null || true
fi
echo "  :: Done!"
