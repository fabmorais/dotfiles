-- Baldr (desktop): single ultrawide over DisplayPort.
-- Loaded by monitors.lua instead of the Tyr laptop layout.
-- Empty output = any monitor (the DP port name depends on the GPU connector).
hl.monitor({
	output = "",
	mode = "3440x1440@165",
	position = "0x0",
	scale = "1",
	vrr = 2, -- FreeSync in fullscreen only (VA panels flicker with VRR on the desktop)
})

-- Globals the Tyr layout exports (keybinds.lua, Noctalia AC hooks). No panel,
-- no lid, no AC here: keep them as harmless no-ops.
apply_monitor_layout = function() end
has_monitor_output = function()
	return false
end
has_external_output = function()
	return true
end
