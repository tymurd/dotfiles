local mainMod = "SUPER"
local terminal = "foot"
local shell = "noctalia msg " -- noctalia IPC prefix (`noctalia msg --help` lists everything)
local hyprDir = os.getenv("HOME") .. "/.config/hypr"

hl.monitor({
	output = "eDP-1",
	mode = "2560x1600@120",
	position = "auto",
	scale = 1,
	supports_hdr = -1, -- force HDR off
	vrr = 1,
})

-- Desktop monitors (layout mirrors ~/.config/sway/config)
hl.monitor({
	output = "DP-1",
	mode = "2560x1440@144",
	position = "1920x150",
	scale = 1,
	supports_hdr = -1, -- force HDR off
	vrr = 1, -- adaptive_sync on
})

hl.monitor({
	output = "DP-2",
	mode = "1920x1080@60",
	position = "0x0",
	scale = 1,
	supports_hdr = -1, -- force HDR off
})

hl.monitor({
	output = "HDMI-A-2",
	mode = "1920x1080@60",
	position = "0x1080",
	scale = 1,
	supports_hdr = -1, -- force HDR off
})

hl.monitor({
	output = "",
	mode = "preferred",
	position = "auto",
	scale = 1,
	supports_hdr = -1, -- force HDR off
})

-- Workspace -> monitor mapping (same as sway): 1,4 main; 2,5 top-left; 3,6 bottom-left
local workspaceMonitors = {
	{ ws = 1, monitor = "DP-1", default = true },
	{ ws = 4, monitor = "DP-1" },
	{ ws = 2, monitor = "DP-2", default = true },
	{ ws = 5, monitor = "DP-2" },
	{ ws = 3, monitor = "HDMI-A-2", default = true },
	{ ws = 6, monitor = "HDMI-A-2" },
}
for _, w in ipairs(workspaceMonitors) do
	hl.workspace_rule({ workspace = tostring(w.ws), monitor = w.monitor, default = w.default or false })
end

hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland")

hl.on("hyprland.start", function()
	-- hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
	hl.exec_cmd(
		"dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP=Hyprland XDG_SESSION_TYPE=wayland XDG_RUNTIME_DIR MOZ_ENABLE_WAYLAND=1 ELECTRON_OZONE_PLATFORM_HINT=auto QT_QPA_PLATFORM=wayland XCURSOR_THEME=Adwaita XCURSOR_SIZE=24"
	)
	hl.exec_cmd("hyprctl setcursor Adwaita 24")
	-- hl.exec_cmd("swaybg -i " .. hyprDir .. "/wallpaper_1440p.png -m fill") -- noctalia owns the wallpaper now
	-- hl.exec_cmd("mako")
	-- hl.exec_cmd("waybar")
	hl.exec_cmd(hyprDir .. "/scripts/primarymonitorset.sh")
	hl.exec_cmd("noctalia")
	hl.exec_cmd("wl-paste --watch cliphist store") -- clipboard history (needs cliphist)
	hl.exec_cmd("easyeffects --gapplication-service") -- run EasyEffects in background (no window)
end)

hl.config({
	general = {
		gaps_in = 0, -- 3
		gaps_out = 0, -- 6

		border_size = 0, -- 1

		col = {
			active_border = "rgba(ffffffff)",
			inactive_border = "rgba(444444ff)",
		},

		resize_on_border = false,
		allow_tearing = false,
		layout = "dwindle",
	},

	decoration = {
		rounding = 0, -- 16
		shadow = {
			enabled = false,
			range = 4,
			render_power = 3,
			color = 0xee1a1a1a,
		},
		blur = {
			enabled = true,
			size = 8,
			passes = 2,
			vibrancy = 0.1696,
		},
	},

	animations = {
		enabled = false, -- true
	},

	dwindle = {
		preserve_split = true,
	},

	render = {
		cm_enabled = false, -- no color-management protocol: apps never see HDR support
		cm_auto_hdr = 0, -- never auto-switch to HDR on fullscreen (SDR everywhere)
		send_content_type = true,
		direct_scanout = 1, -- fullscreen apps go straight to the display, skipping compositing
	},

	misc = {
		force_default_wallpaper = 0,
		disable_hyprland_logo = true,
		allow_session_lock_restore = true,
	},
})

hl.layer_rule({
	name = "noctalia-blur",
	match = { namespace = "^noctalia-.*" },
	blur = true,
	blur_popups = true,
	ignore_alpha = 0.2,
})

local suppressMaximizeRule = hl.window_rule({
	-- Ignore maximize requests from all apps. You'll probably like this.
	name = "suppress-maximize-events",
	match = { class = ".*" },

	suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
	-- Fix some dragging issues with XWayland
	name = "fix-xwayland-drags",
	match = {
		class = "^$",
		title = "^$",
		xwayland = true,
		float = true,
		fullscreen = false,
		pin = false,
	},

	no_focus = true,
})

hl.animation({ leaf = "global", enabled = true, speed = 4, bezier = "default" })

hl.config({
	input = {
		kb_layout = "us,ru,ua",
		kb_options = "grp:win_space_toggle",

		follow_mouse = 1,

		accel_profile = "flat",
		sensitivity = 0,

		touchpad = {
			tap_to_click = true,
			natural_scroll = true,
			disable_while_typing = false,
		},
	},
})

hl.device({
	name = "asue1211:00-04f3:3211-touchpad",
	accel_profile = "adaptive",
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())
-- noctalia panels (ids: clipboard, control-center, launcher, session, tray-drawer, wallpaper)
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(shell .. "panel-toggle launcher"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(shell .. "panel-toggle clipboard"))
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(shell .. "panel-toggle control-center"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd(shell .. "panel-toggle control-center notifications"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(shell .. "panel-toggle control-center system"))

hl.bind(mainMod .. " + escape", hl.dsp.exec_cmd(shell .. "panel-toggle session"))
hl.bind(mainMod .. " + BackSpace", hl.dsp.exec_cmd(shell .. "session lock"))

local dirs = { H = "left", J = "down", K = "up", L = "right" }
for key, dir in pairs(dirs) do
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ direction = dir }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))

hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
	hl.bind("H", hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
	hl.bind("J", hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })
	hl.bind("K", hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
	hl.bind("L", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
	hl.bind("Return", hl.dsp.submap("reset"))
	hl.bind("escape", hl.dsp.submap("reset"))
end)

hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("hyprshot -m region -z --clipboard-only --silent"))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(mainMod .. " + SHIFT + C", hl.dsp.reload_config())

for i = 1, 9 do
	hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })

-- Unity editor (XWayland) never closes its 575x575 "Unity" splash and ignores
-- close requests, leaving a black floating window. Once the main editor window
-- exists (title "Unity - <project> ..."), park the splash on a hidden special workspace.
local function hideUnitySplash()
	local editorUp = false
	for _, w in ipairs(hl.get_windows()) do
		if tostring(w.class):match("^Unity%-") and tostring(w.title):match("^Unity %- ") then
			editorUp = true
		end
	end
	if not editorUp then
		return
	end
	for _, w in ipairs(hl.get_windows()) do
		if w.title == "Unity" and tostring(w.class):match("^Unity%-") then
			hl.dispatch(hl.dsp.window.move({ workspace = "special:unityjunk", window = w, follow = false }))
		end
	end
end
hl.on("window.open", function()
	pcall(hideUnitySplash)
end)
hl.on("window.title", function()
	pcall(hideUnitySplash)
end)
