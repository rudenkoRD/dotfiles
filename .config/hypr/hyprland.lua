-- Migrated from hyprland.conf (Hyprland 0.57 dropped hyprlang)

hl.monitor({ output = "",         mode = "preferred",       position = "auto", scale = "auto" })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@74.97", position = "auto", scale = 1 })

local terminal    = "alacritty"
local fileManager = "dolphin"
local menu        = "walker"

hl.on("hyprland.start", function()
    hl.exec_cmd("waybar & swaync & hypridle & hyprpaper")
    hl.exec_cmd("elephant & walker --gapplication-service")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
end)

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.config({
    general = {
        gaps_in = 0,
        gaps_out = 0,
        border_size = 1,
        col = {
            active_border   = "rgb(665c54)",
            inactive_border = "rgba(00000000)",
        },
        resize_on_border = false,
        allow_tearing = true,
        layout = "dwindle",
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        shadow = { enabled = true, range = 4, render_power = 3, color = 0xee1a1a1a },
        blur   = { enabled = true, size = 3, passes = 1, vibrancy = 0.1696 },
    },
    animations = { enabled = true },
    dwindle = { preserve_split = true },
    master  = { new_status = "master" },
    misc = { force_default_wallpaper = -1, disable_hyprland_logo = false },
    input = {
        kb_layout = "us,ru,ua",
        kb_options = "ctrl:nocaps,grp:toggle",
        follow_mouse = 1,
        sensitivity = -0.3,
        scroll_factor = 0.3,
        touchpad = { natural_scroll = false },
    },
    debug = { disable_logs = false },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

for _, a in ipairs({
    { "global",        10,   "default" },
    { "border",        5.39, "easeOutQuint" },
    { "windows",       4.79, "easeOutQuint" },
    { "windowsIn",     4.1,  "easeOutQuint", "popin 87%" },
    { "windowsOut",    1.49, "linear",       "popin 87%" },
    { "fadeIn",        1.73, "almostLinear" },
    { "fadeOut",       1.46, "almostLinear" },
    { "fade",          3.03, "quick" },
    { "layers",        3.81, "easeOutQuint" },
    { "layersIn",      4,    "easeOutQuint", "fade" },
    { "layersOut",     1.5,  "linear",       "fade" },
    { "fadeLayersIn",  1.79, "almostLinear" },
    { "fadeLayersOut", 1.39, "almostLinear" },
    { "workspaces",    1.94, "almostLinear", "fade" },
    { "workspacesIn",  1.21, "almostLinear", "fade" },
    { "workspacesOut", 1.94, "almostLinear", "fade" },
}) do
    hl.animation({ leaf = a[1], enabled = true, speed = a[2], bezier = a[3], style = a[4] })
end

hl.window_rule({ name = "no-border-wtv1", match = { float = false, workspace = "w[tv1]" }, border_size = 0 })
hl.window_rule({ name = "no-border-f1",   match = { float = false, workspace = "f[1]" },   border_size = 0 })
hl.window_rule({ name = "cyberpunk-tearing", match = { class = "^(steam_app_1091500)$" }, immediate = true })
hl.window_rule({ name = "rdr2-fullscreen", match = { class = "^(steam_app_1174180)$" }, fullscreen = true, immediate = true })

hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })

-- Binds
local mod = "ALT"
local function b(keys, d, opts) hl.bind(keys, d, opts) end

b(mod .. " + return", hl.dsp.exec_cmd(terminal))
b(mod .. " + C",      hl.dsp.window.close())
b(mod .. " + M",      hl.dsp.exit())
b(mod .. " + E",      hl.dsp.exec_cmd(fileManager))
b(mod .. " + V",      hl.dsp.window.float({ action = "toggle" }))
b(mod .. " + space",  hl.dsp.exec_cmd(menu))
b(mod .. " + W",      hl.dsp.exec_cmd("walker -m windows"))
b(mod .. " + B",      hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))
b(mod .. " + P",      hl.dsp.window.pseudo())
b(mod .. " + F",      hl.dsp.window.fullscreen())
b("F8",               hl.dsp.exec_cmd("hyprshot -m window"))
b("SHIFT + F8",       hl.dsp.exec_cmd("hyprshot -m region"))
b("SUPER + L",        hl.dsp.exec_cmd("hyprlock"))

local dirs = { h = { "left", -40, 0 }, j = { "down", 0, 40 }, k = { "up", 0, -40 }, l = { "right", 40, 0 } }
for key, d in pairs(dirs) do
    b(mod .. " + " .. key,             hl.dsp.focus({ direction = d[1] }))
    b(mod .. " + SHIFT + " .. key,     hl.dsp.window.move({ direction = d[1] }))
    b(mod .. " + CTRL + " .. key,      hl.dsp.window.resize({ x = d[2], y = d[3], relative = true }), { repeating = true })
end

for i = 1, 10 do
    local key = i % 10
    b(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    b(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

b(mod .. " + S",          hl.dsp.workspace.toggle_special("magic"))
b(mod .. " + SHIFT + S",  hl.dsp.window.move({ workspace = "special:magic" }))
b(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
b(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
b(mod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
b(mod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

local le = { locked = true, repeating = true }
b("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), le)
b("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), le)
b("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), le)
b("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), le)
b("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 10%+"), le)
b("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"), le)
b("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
b("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
b("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
b("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
