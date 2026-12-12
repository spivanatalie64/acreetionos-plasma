#!/bin/bash
# Launch the Calamares system installer with live-environment fixes applied
cp /mkinitcpio/mkinitcpio.conf /etc/mkinitcpio.conf
sudo pacman-key --init
sudo pacman -Syy
sudo pacman -S pacman --noconfirm --overwrite '*'
# Install the AcreetionOS Calamares config from the bundled package file
# (works offline — no package repo required). The package is unsigned, so
# install with a relaxed-signature config generated on the fly.
if [ -f /root/acreetionos-calamares-config-*.pkg.tar.zst ]; then
  sudo sed -E '/^\[options\]/,/^\[[^o]/{
    s/^#?SigLevel[[:space:]]*=.*/SigLevel = Optional/
    s/^#?LocalFileSigLevel[[:space:]]*=.*/LocalFileSigLevel = Optional/
    s/^#?CheckSpace[[:space:]]*$/#CheckSpace/
  }' /etc/pacman.conf > /tmp/pacman-local.conf
  sudo pacman --config /tmp/pacman-local.conf -U /root/acreetionos-calamares-config-*.pkg.tar.zst --noconfirm --overwrite '*'
fi
exec calamares -d8 > /root/calamares.log 2>&1
