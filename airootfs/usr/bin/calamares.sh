#!/bin/bash
# Launch the Calamares system installer with live-environment fixes applied
cp /mkinitcpio/mkinitcpio.conf /etc/mkinitcpio.conf
sudo pacman-key --init
sudo pacman -Syy
sudo pacman -S pacman --noconfirm --overwrite '*'
# Install the AcreetionOS Calamares config from the bundled package file
# (works offline — no package repo required). The package is unsigned, so
# install with a relaxed-signature config generated on the fly.
# Test -f on the first match only: -f doesn't glob (SC2144) — with zero
# matches pkgs[0] is the literal pattern and the test is false, with one
# or more it tests a real file. The redirect below was never privileged
# (sudo doesn't affect the shell's redirection, SC2024), so sed runs plain:
# it only reads the world-readable /etc/pacman.conf.
pkgs=(/root/acreetionos-calamares-config-*.pkg.tar.zst)
if [ -f "${pkgs[0]}" ]; then
  sed -E '/^\[options\]/,/^\[[^o]/{
    s/^#?SigLevel[[:space:]]*=.*/SigLevel = Optional/
    s/^#?LocalFileSigLevel[[:space:]]*=.*/LocalFileSigLevel = Optional/
    s/^#?CheckSpace[[:space:]]*$/#CheckSpace/
  }' /etc/pacman.conf > /tmp/pacman-local.conf
  sudo pacman --config /tmp/pacman-local.conf -U "${pkgs[@]}" --noconfirm --overwrite '*'
fi
exec calamares > /root/calamares.log 2>&1
