-- Blue Fire OS v0.5.2 — Hyprland 0.57+ Configuration

local home = os.getenv("HOME")
dofile(home .. "/.config/hypr/scale.lua")

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("QT_QPA_PLATFORMTHEME", "kde")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- Launch taskbar, wallpaper, notifications, and clipboard watcher immediately
hl.exec_cmd("/usr/local/bin/bluefire-hypr-init")

hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = {
            natural_scroll = true,
        },
    },
    dwindle = {
        preserve_split = true,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})

dofile(home .. "/.config/hypr/theme.lua")
dofile(home .. "/.config/hypr/vm-fallback.lua")
dofile(home .. "/.config/hypr/plugins.lua")

-- Centered floating window rule for Blue Fire Theme Hub (never clips at 0.85x-1.5x scale)
hl.window_rule({
    name = "bluefire-theme-hub-float",
    match = { title = ".*Blue Fire Theme Hub.*" },
    float = true,
    size = "(monitor_w * 0.85) (monitor_h * 0.85)",
    center = true,
})

local mainMod = "SUPER"

-- Windows-style App Launcher (tap Super alone -> immediate type-to-search), Terminals & Files
hl.bind("SUPER_L", hl.dsp.exec_cmd("pkill wofi || wofi --show drun"), { release = true })
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd("pkill wofi || wofi --show drun"))
hl.bind("ALT + Space", hl.dsp.exec_cmd("pkill wofi || wofi --show drun"))
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd("dolphin"))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("/usr/local/bin/bluefire-show-desktop"))
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd("/usr/local/bin/bluefire-wallpaper-switcher"))

-- Windows-style Window Controls, Alt+Tab Switcher & Emergency Recovery
hl.bind("ALT + F4", hl.dsp.window.close())
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind("ALT + Tab", hl.dsp.layout("cyclenext"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.layout("cycleprev"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("/usr/local/bin/bluefire-minimize-window"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.workspace.toggle_special("minimized"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.workspace.toggle_special("minimized"))
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("/usr/local/bin/bluefire-logout"))
hl.bind("CTRL + ALT + BackSpace", hl.dsp.exec_cmd("/usr/local/bin/bluefire-emergency-reset"))

hl.bind(mainMod .. " + SHIFT + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + F", hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd("cliphist list | wofi --dmenu -p Clipboard | cliphist decode | wl-copy"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy && notify-send -a "Blue Fire OS" "Screenshot" "Area copied to clipboard"'))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd("plasma-systemmonitor || kitty -e top"))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + I", hl.dsp.exec_cmd("bluefire-control-center"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("bluefire-theme-hub"))
hl.bind(mainMod .. " + SHIFT + Escape", hl.dsp.exec_cmd("/usr/local/bin/bluefire-session-switch plasma"))

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pamixer -i 5"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pamixer -d 5"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("pamixer -t"), { locked = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
