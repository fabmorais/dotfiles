-- Monitor layout and workspace pinning — sourced from hyprland.lua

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

local function apply_layout(removed)
	local external = has_output("DP-3", removed)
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

	-- projector above laptop
	hl.monitor({
		output = "HDMI-A-1",
		mode = "1920x1080@60",
		position = (lx + 960) .. "x-1080",
		scale = "1",
	})
end

apply_layout()
-- Global so `hyprctl eval 'apply_monitor_layout()'` can re-apply it (Noctalia AC hooks)
apply_monitor_layout = apply_layout
-- Global so keybinds.lua can check for the ultrawide on lid close
has_monitor_output = has_output
hl.on("monitor.added", function()
	apply_layout()
end)
hl.on("monitor.removed", function(m)
	-- Ultrawide unplugged in clamshell: panel comes back, no lock/suspend
	-- (a lock client dies on the output churn). Noctalia idle locks/suspends.
	apply_layout(m)
end)

-- Workspace → monitor pinning
hl.workspace_rule({ workspace = "1", monitor = "DP-3", default = true })
hl.workspace_rule({ workspace = "2", monitor = "DP-3" })
hl.workspace_rule({ workspace = "3", monitor = "DP-3" })
hl.workspace_rule({ workspace = "4", monitor = "DP-3" })
-- ws 5 lives on the laptop panel. Single name-based rule: two rules broke
-- (the absent one wins -> fallback to DP-3) and `desc:` doesn't work in
-- workspace rules under the Lua parser. eDP-2 = dGPU (current/normal mode).
-- If you switch to iGPU mode (panel becomes eDP-1), change this to eDP-1.
hl.workspace_rule({ workspace = "5", monitor = "eDP-2", default = true })
