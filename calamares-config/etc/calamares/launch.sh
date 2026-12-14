#!/usr/bin/env bash
# Restored verbatim (one notation modernisation) from upstream
# salientos/salientos-calamares-xfce-config etc/calamares/launch.sh —
# this copy previously held a saved GitHub HTML page, not the script,
# which broke shellcheck parsing (SC1073) and would have installed
# 1,747 lines of HTML as /etc/calamares/launch.sh via the Makefile.

## Check it booted using 'Copy to RAM' mode
DIR="/etc/calamares"
KERNEL="$(uname -r)"

if [[ -d "/run/archiso/copytoram" ]]; then
	sudo sed -i -e 's|/run/archiso/bootmnt/arch/x86_64/airootfs.sfs|/run/archiso/copytoram/airootfs.sfs|g' "$DIR"/modules/unpackfs.conf
	sudo sed -i -e "s|/run/archiso/bootmnt/arch/boot/x86_64/vmlinuz-linux|/usr/lib/modules/$KERNEL/vmlinuz|g" "$DIR"/modules/unpackfs.conf
fi

## Launch calamare installer accordingly
pkexec calamares
