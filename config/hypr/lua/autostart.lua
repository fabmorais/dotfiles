-- autostart — sourced from hyprland.lua

hl.on("hyprland.start", function()
	-- kwallet unlock (pam_kwallet_init) is handled by XDG autostart — shared with KDE.
	-- Noctalia shell — start first so it claims the tray watcher before tray apps register.
	-- Its storage key must live in the PAM-unlocked "login" keyring (set as default), or
	-- the clipboard history comes up empty after every boot.
	hl.exec_cmd("env DOCKER_CONTEXT=odin noctalia -d") -- mini-docker plugin targets odin
	hl.exec_cmd("sway-audio-idle-inhibit")
	-- Lid is handled by the binds in keybinds.lua (clamshell vs suspend). Without
	-- this, logind suspends on its own when DP-3 is unplugged with the lid closed
	-- (no longer "docked"), and the output churn mid-suspend kills Xwayland and
	-- hyprlock. Only held while Hyprland runs: SDDM/TTY/KDE keep logind's policy.
	hl.exec_cmd("systemd-inhibit --what=handle-lid-switch --who=Hyprland --why='Lid handled by Hyprland binds' --mode=block sleep infinity")
	-- Idle (lock 5 min / screen off 8 / lock+suspend 15) and the lock screen are
	-- Noctalia's ([idle] + [lockscreen] in its config.toml). hypridle unit is
	-- disabled; hypridle.conf kept as the rollback path.
	hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent") -- polkit GUI prompts (timeshift, etc.)

	-- Pinned apps per workspace (silent = don't steal focus on launch).
	-- Uses the dispatcher form because hl.exec_cmd() takes no rules table;
	-- hl.dsp.exec_cmd does, and hl.dispatch() invokes it imperatively.
	hl.dispatch(hl.dsp.exec_cmd("firefox", { workspace = "1 silent" }))
	hl.dispatch(hl.dsp.exec_cmd("alacritty", { workspace = "2 silent" }))
	hl.dispatch(hl.dsp.exec_cmd("brave", { workspace = "3 silent" }))
	hl.dispatch(hl.dsp.exec_cmd("/usr/bin/obsidian", { workspace = "special:scratchpad silent" }))

	-- Filen sync client (tray). Delayed so the keyring is unlocked first: started
	-- before it, the app comes up unauthenticated and wipes its sync state.
	-- Moved here from ~/.config/autostart/filen-desktop.desktop (Hidden=true there
	-- now) — two autostarts means two instances, and the second one is a broken
	-- window with no sync in it.
	hl.exec_cmd("sleep 5 && filen-desktop")

	-- OpenSnitch firewall prompts/tray (daemon is the opensnitchd system service).
	-- Delayed so Noctalia already owns the tray watcher; the XDG autostart entry in
	-- ~/.config/autostart stays Hidden=true to avoid a second instance.
	hl.exec_cmd("sleep 3 && opensnitch-ui")

	-- Solaar must stay running: the kernel (hid-logitech-hidpp) re-enables the
	-- mouse hi-res wheel on every receiver reconnect, which makes the wheel send
	-- reverse 1/8 ticks (scroll "bounce"). Solaar re-applies Scroll Wheel
	-- Resolution OFF each time. Delayed like opensnitch-ui for the tray.
	hl.exec_cmd("sleep 3 && solaar --window=hide")

	-- Noctalia never re-probes DDC after resume (monitor brightness slider vanishes); restart
	-- it once the monitor answers DDC again.
	-- Still needed (checked 2026-12-01): after suspends >1h the monitor misses DDC
	-- right after resume ~50% of the time (0 of 49 under 5 min), and Noctalia's
	-- single 1 s retry falls in the same window.
	hl.exec_cmd("$HOME/.local/bin/noctalia-ddc-resume")

	-- Clipboard watcher (cliphist)
	-- hl.exec_cmd("wl-paste --type text  --watch cliphist store")
	-- hl.exec_cmd("wl-paste --type image --watch cliphist store")

	-- hyprpm reload
	hl.exec_cmd("sleep 1 && hyprpm reload")
end)
