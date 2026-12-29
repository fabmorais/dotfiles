-- Misc behaviors + XWayland — sourced from hyprland.lua
hl.config({
	misc = {
		allow_session_lock_restore = true,
		focus_on_activate = false,
		disable_hyprland_logo = true, -- plain background when no wallpaper surface is mapped
		force_default_wallpaper = 0,
	},

	xwayland = {
		force_zero_scaling = true, -- X11 apps render sharp (native res) instead of blurry-scaled
	},

	render = {
		cm_auto_hdr = 0, -- no auto HDR/colorspace switch in fullscreen: the external monitor (SDR-only EDID) blanks on mode change
	},
})
