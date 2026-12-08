#!/usr/bin/env bash
# Tyr (ASUS ROG G14): asus-linux repo for linux-g14, asusctl, supergfxctl.
set -euo pipefail

KEY=8F654886F17D497FEFE3DB448B15A6B0E9A3FA35

if ! grep -q '^\[g14\]' /etc/pacman.conf; then
    sudo pacman-key --recv-keys "$KEY"
    sudo pacman-key --lsign-key "$KEY"
    printf '\n[g14]\nServer = https://arch.asus-linux.org\n' | sudo tee -a /etc/pacman.conf >/dev/null
fi
