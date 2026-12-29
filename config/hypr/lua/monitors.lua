-- Monitor layout and workspace pinning — sourced from hyprland.lua

-- Per-host layout: other hosts load lua/hosts/<host>.lua; the rest of this
-- file is Tyr (G14 laptop: panel + ultrawide over DP-3/HDMI, lid, AC).
local hostfile = io.open("/etc/hostname")
local host = hostfile and hostfile:read("*l"):lower() or "tyr"
if hostfile then
	hostfile:close()
end
if host ~= "tyr" then
	require("lua.hosts." .. host)
	return
end

-- Layout is dynamic: Wine/Proton treats the output at 0x0 as the primary
-- monitor, so when the ultrawide (DP-3) is connected it owns the origin and
-- the laptop panel sits at negative X (physical layout unchanged: laptop
-- left, ultrawide right). Without DP-3 the laptop goes back to 0x0.
local LAPTOP_W = 2048 -- 2560 / 1.25 (logical width)

local function has_output(name, removed)
	local removed_name = type(removed) == "table" and removed.name or removed
	for _, m in ipairs(hl.get_monitors()) do
		if m.name == name and m.name ~= removed_name then
			return true
		end
	end
	return false
end

-- Laptop panel refresh follows the charger: 120 Hz on AC, 60 Hz on battery.
local function on_ac()
	local f = io.open("/sys/class/power_supply/AC0/online")
	if not f then
		return true
	end
	local v = f:read("*l")
	f:close()
	return v == "1"
end

-- Read the lid from ACPI every time instead of tracking it in a global:
-- a global resets on `hyprctl reload` / startup with the lid already closed,
-- and can miss the lid-open event across suspend.
local function lid_closed()
	local f = io.open("/proc/acpi/button/lid/LID/state")
	if not f then
		return false
	end
	local v = f:read("*a")
	f:close()
	return v:find("closed") ~= nil
end

-- The ultrawide comes in over DP-3 (USB-C) or HDMI-A-1 (G14 HDMI, wired to the
-- dGPU). DP-3 wins if both are present.
local EXTERNALS = { "DP-3", "HDMI-A-1" }

local function external_output(removed)
	for _, name in ipairs(EXTERNALS) do
		if has_output(name, removed) then
			return name
		end
	end
	return nil
end

-- Workspaces 1-4 follow whichever output the ultrawide is on. Re-declared on
-- every layout change: a static rule per output breaks (the absent one wins).
local function pin_workspaces(ext)
	for ws = 1, 4 do
		hl.workspace_rule({ workspace = tostring(ws), monitor = ext, default = ws == 1 })
	end
end

-- Rules only apply to new workspaces: pull already-open 1-4 onto the ultrawide
-- when it shows up (they were parked on the laptop panel while it was absent).
local function move_workspaces(ext)
	for ws = 1, 4 do
		pcall(hl.dispatch, hl.dsp.workspace.move({ workspace = tostring(ws), monitor = ext }))
	end
end

local function apply_layout(removed)
	local ext = external_output(removed)
	local external = ext ~= nil
	local lx = external and -LAPTOP_W or 0
	local panel_hz = on_ac() and 120 or 60
	-- Lid closed + ultrawide connected: panel off (clamshell)
	local panel_off = lid_closed() and external

	-- laptop panel on iGPU mode
	hl.monitor({
		output = "eDP-1",
		mode = "2560x1600@60",
		position = lx .. "x0",
		scale = "1.25",
		disabled = panel_off,
	})

	-- laptop panel (the real active output, regardless of GPU mode)
	hl.monitor({
		output = "eDP-2",
		mode = "2560x1600@" .. panel_hz,
		position = lx .. "x0",
		scale = "1.25",
		disabled = panel_off,
	})

	-- external ultrawide (right)
	hl.monitor({
		output = "DP-3",
		mode = "3440x1440@165",
		position = "0x0",
		scale = "1",
	})

	-- same ultrawide over HDMI (HDMI 2.0b on the G14 tops out at 100 Hz here).
	-- If DP-3 is also connected, sit to its right instead of fighting for 0x0.
	hl.monitor({
		output = "HDMI-A-1",
		mode = "3440x1440@100",
		position = (ext == "HDMI-A-1") and "0x0" or "3440x0",
		scale = "1",
	})

	pin_workspaces(ext or "DP-3")
end

apply_layout()
-- Global so `hyprctl eval 'apply_monitor_layout()'` can re-apply it (Noctalia AC hooks)
apply_monitor_layout = apply_layout
-- Globals so keybinds.lua can check for the ultrawide on lid close
has_monitor_output = has_output
-- Global so the lid bind keeps Tyr awake on AC (ssh sessions from Baldr)
on_ac_power = on_ac
has_external_output = function()
	return external_output() ~= nil
end
hl.on("monitor.added", function()
	apply_layout()
	local ext = external_output()
	if ext then
		move_workspaces(ext)
	end
end)
hl.on("monitor.removed", function(m)
	-- Ultrawide unplugged in clamshell: panel comes back, no lock/suspend
	-- (a lock client dies on the output churn). Noctalia idle locks/suspends.
	apply_layout(m)
end)

-- Workspace → monitor pinning: ws 1-4 are set by pin_workspaces() in apply_layout().
-- ws 5 lives on the laptop panel. Single name-based rule: two rules broke
-- (the absent one wins -> fallback to DP-3) and `desc:` doesn't work in
-- workspace rules under the Lua parser. eDP-2 = dGPU (current/normal mode).
-- If you switch to iGPU mode (panel becomes eDP-1), change this to eDP-1.
hl.workspace_rule({ workspace = "5", monitor = "eDP-2", default = true })
