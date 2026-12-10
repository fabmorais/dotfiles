# Fresh install

Two layers:

1. **archinstall** lays down the base system from `archinstall-<host>.json`
   (bootloader, kernels, locale, zram, NetworkManager). Disk layout and the
   user are left out on purpose: you pick them in the menu, so a saved config
   can never wipe the wrong disk.
2. **`./setup install`** does the rest: repos (multilib, chaotic-aur, host
   extras), packages, services, dotfiles and system tweaks (`hosts/common`,
   `hosts/<host>`). Packages come in modules: `base` (always, includes a
   minimal Plasma session as failover), `gaming`, `work`, `extra`, plus the
   host's own hardware list. It asks for the host and the modules, defaulting
   to `packages/<host>/profile`. Re-running is safe: installed packages and
   enabled services are skipped.

## Baldr

From the Arch ISO:

```sh
archinstall --config-url https://raw.githubusercontent.com/fabmorais/dotfiles/main/install/archinstall-baldr.json
```

In the menu:

- **Disk configuration** → best-effort layout → the target disk → btrfs,
  default subvolumes, compression on.
- **Authentication** → create the user (sudo) and root password.
- Install, reboot, log in on the TTY.

Then:

```sh
git clone https://github.com/fabmorais/dotfiles ~/Projects/Personal/dotfiles
cd ~/Projects/Personal/dotfiles
./setup install
reboot
```
