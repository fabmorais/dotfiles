#!/usr/bin/env bash
# Tyr-only system tweaks. Run by ./setup install after hosts/common/post.sh.
# Idempotent: every step checks before changing anything.
set -euo pipefail

# udev rules (copied, not symlinked: udev reads /etc/udev/rules.d before /home is mounted)
changed=0
for rule in "$DOTFILES"/hosts/tyr/udev/*.rules; do
    [[ -e "$rule" ]] || continue
    dest="/etc/udev/rules.d/${rule##*/}"
    if ! cmp -s "$rule" "$dest"; then
        sudo install -m 644 "$rule" "$dest"
        changed=1
    fi
done
if ((changed)); then
    sudo udevadm control --reload
    sudo udevadm trigger --subsystem-match=usb
fi
