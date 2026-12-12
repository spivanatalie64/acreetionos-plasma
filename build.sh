#!/usr/bin/env bash
# build.sh — Build AcreetionOS-Plasma ISO
# NOTE: deliberately no 'set -e' — mkarchiso can exit non-zero after a valid ISO.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="${OUTPUT_DIR:-${SCRIPT_DIR}/ISO}"
cd "$SCRIPT_DIR" || exit 1
echo "  :: AcreetionOS-Plasma — Building ISO"
echo "  :: Output: ${OUTPUT_DIR}"
if [ -f ./generate-build-info.sh ]; then ./generate-build-info.sh; fi

# ── Build acreetionos-calamares-config package + local repo ───────────────
echo "  :: Building acreetionos-calamares-config package..."
if [ -d ./calamares-config ]; then
  ( cd ./calamares-config && makepkg --noconfirm -Cf ) || true
  mkdir -p ./repo
  cp -f ./calamares-config/*.pkg.tar.zst ./repo/ 2>/dev/null || true
  repo-add ./repo/acreetionos-local.db.tar.zst ./repo/*.pkg.tar.zst 2>/dev/null || true
  echo "  :: Package repo ready at ./repo/"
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
