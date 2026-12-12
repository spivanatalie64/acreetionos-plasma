#!/bin/bash
# Launch the Calamares system installer with live-environment fixes applied
cp /mkinitcpio/mkinitcpio.conf /etc/mkinitcpio.conf
sudo pacman-key --init
sudo pacman -Syy
sudo pacman -S pacman --noconfirm --overwrite '*'
# Install the AcreetionOS Calamares config from the bundled package file
# (works offline — no package repo required)
if [ -f /root/acreetionos-calamares-config-*.pkg.tar.zst ]; then
  sudo pacman -U /root/acreetionos-calamares-config-*.pkg.tar.zst --noconfirm --overwrite '*'
fi
exec calamares -d8 > /root/calamares.log 2>&1
