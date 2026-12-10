#!/usr/bin/env bash
# System tweaks shared by every host. Run by ./setup install after packages.
# Idempotent: every step checks before changing anything.
set -euo pipefail

# zram is the only swap: zswap in front of zram froze the box under memory pressure
if [[ -f /etc/default/grub ]] && ! grep -q 'zswap.enabled=0' /etc/default/grub; then
    sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="/&zswap.enabled=0 /' /etc/default/grub
    sudo grub-mkconfig -o /boot/grub/grub.cfg
fi

# docker without sudo (takes effect on next login). Docker comes with the work module.
if getent group docker >/dev/null && ! id -nG "$USER" | grep -qw docker; then
    sudo usermod -aG docker "$USER"
fi
