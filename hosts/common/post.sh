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

# SDDM theme (sddm-custom). Main.qml/metadata from the repo; theme.conf is regenerated
# by Noctalia's sddm_theme template, so it's only seeded. The theme dir is user-owned so
# Noctalia can write theme.conf and the wallpaper hook can copy assets/background.jpg.
DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
THEME=/usr/share/sddm/themes/sddm-custom
sudo install -d -o "$USER" -g "$USER" "$THEME" "$THEME/assets"
install -m 644 "$DOTFILES/sddm/sddm-custom/Main.qml" "$DOTFILES/sddm/sddm-custom/metadata.desktop" "$THEME/"
if [[ ! -e "$THEME/theme.conf" ]]; then
    install -m 644 "$DOTFILES/sddm/sddm-custom/theme.conf" "$THEME/theme.conf"
fi
if ! cmp -s "$DOTFILES/sddm/theme.conf" /etc/sddm.conf.d/theme.conf; then
    sudo install -D -m 644 "$DOTFILES/sddm/theme.conf" /etc/sddm.conf.d/theme.conf
fi

# Firefox prefs as default prefs (every profile, no profile path needed). Symlink:
# edits in the repo apply on the next Firefox start. pacman leaves the extra file alone.
FF_PREFS=/usr/lib/firefox/browser/defaults/preferences
if [[ -d "$FF_PREFS" && "$(readlink "$FF_PREFS/dotfiles.js")" != "$DOTFILES/firefox/prefs.js" ]]; then
    sudo ln -sfn "$DOTFILES/firefox/prefs.js" "$FF_PREFS/dotfiles.js"
fi
