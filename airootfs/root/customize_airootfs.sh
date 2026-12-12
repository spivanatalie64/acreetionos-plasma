#!/usr/bin/env bash
# customize_airootfs.sh — runs inside the build chroot before squashing
set -e
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen
ln -sf /usr/share/zoneinfo/UTC /etc/localtime
for svc in NetworkManager.service sshd.service choose-mirror.service \
           pacman-init.service reflector.service chronyd.service; do
  if [ -e "/usr/lib/systemd/system/$svc" ] || [ -e "/etc/systemd/system/$svc" ]; then
    systemctl enable "$svc" || true
  fi
done
passwd -d root
cat > /etc/hosts <<- 'HOSTS_EOF'
127.0.0.1   localhost
::1         localhost
127.0.1.1   acreetionos-live.localdomain acreetionos-live
HOSTS_EOF

# Install AcreetionOS Calamares config from bundled package (no repo needed)
# The package is unsigned, so install with a relaxed-signature config
# generated on the fly (leaves /etc/pacman.conf untouched).
if [ -f /root/acreetionos-calamares-config-*.pkg.tar.zst ]; then
  sed -E '/^\[options\]/,/^\[[^o]/{
    s/^#?SigLevel[[:space:]]*=.*/SigLevel = Optional/
    s/^#?LocalFileSigLevel[[:space:]]*=.*/LocalFileSigLevel = Optional/
    s/^#?CheckSpace[[:space:]]*$/#CheckSpace/
  }' /etc/pacman.conf > /tmp/pacman-local.conf
  pacman --config /tmp/pacman-local.conf -U /root/acreetionos-calamares-config-*.pkg.tar.zst --noconfirm --overwrite '*'
fi

echo "customize_airootfs.sh: done"
