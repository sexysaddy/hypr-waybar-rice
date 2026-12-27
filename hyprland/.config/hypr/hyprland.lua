-- #######################################################################################
-- HYPRLAND LUA CONFIG.
-- Ported from hyprland.conf (hyprlang -> Lua) by Purah.
-- Uses the Hyprland 0.55+ Lua API: https://wiki.hypr.land/configuring/
-- #######################################################################################

--################
--## MONITORS ###
--################

require("monitors")

--################
--## PLUGINS ####
--################
-- В конфиге были `plugin = ...` (hyprglass, hyprwalk, hyprcursorfx).
-- В Lua-конфиге их грузим через hl.plugin.load(); настройки плагинов
-- задаются их собственным Lua-неймспейсом, если плагин его регистрирует
-- (hl.plugin.<имя>({...})). Если плагин не умеет Lua — оставь настройки в
-- hyprland.conf (он в 0.57 больше не читается как основной, см. ниже).

hl.plugin.load("/home/xsaddy/.config/hypr/hyprglass.so")
-- hl.plugin.load("/home/xsaddy/dotfiles/hyprland/.config/hypr/hyprwalk/dist/hyprwalk-egor-video-20261018T161702Z.so")
hl.plugin.load("/home/xsaddy/dotfiles/hyprland/.config/hypr/hyprwalk/dist/hyprwalk-egor-video-20261105T200740Z.so")
-- hl.plugin.load("/home/xsaddy/.local/lib/hyprcursorfx/hyprcursorfx.so")
-- hl.plugin.load("/home/xsaddy/.local/lib/hyprcursorfx/hyprcursorfx.so")

--###########################
--## HYPRGLASS SETTINGS #####
--###########################
-- Original .conf block: plugin { hyprglass { ... } } -> Lua API v1.1.1.
-- These MUST be applied via hl.plugin.hyprglass.config() after hl.plugin.load().
if hl.plugin.hyprglass then
    local hg = hl.plugin.hyprglass
    hg.config({
        enabled = true,
        layers = { enabled = true },
        manage_window_blur = true,
        skip_opaque_windows = true,
        default_theme = "dark",

        blur_strength = 1.8,
        blur_iterations = 2,
        refraction_strength = 1.25,
        refraction_flow = 0.0,
        refraction_spread = 0.0,
        chromatic_aberration = 1.00,
        fresnel_strength = 0.8,
        fresnel_tint = 1.2,
        fresnel_color = 0xffffff00,
        specular_strength = 1.85,
        specular_angle = 330.0,
        bevel_strength = 0.1,
        bevel_size = 20.0,
        bevel_angle = 315.0,
        glass_opacity = 1,
        edge_thickness = 0.2,
        lens_distortion = 0.3,
        tint_color = 0x8899aa15,

        dark = {
            brightness = 1.00,
            contrast = 1,
            saturation = 0.85,
            vibrancy = 0.20,
        },
    })

    -- Exclude layer surfaces from glass (from original .conf exclude_namespaces)
    hg.layer("waybar", { exclude = true })
    hg.layer("debug-panel", { exclude = true })
    hg.layer("hyprshot", { exclude = true })
    hg.layer("aero-phone", { exclude = true })
    hg.layer("hyperwidgets-.*", { exclude = true })
end

--##################
--## MY PROGRAMS ###
--##################

-- Set programs that you use
terminal = "kitty"
fileManager = "thunar"
menu = "rofi -show drun"
browser = "firefox"
wallpaper = "waypaper"
spotify = "spotify"

--scripts
HYPR_SCRIPTS = "~/.config/hypr/scripts"
SCREENSHOT_SCRIPT = HYPR_SCRIPTS .. "/screenshot.sh"
WALLPAPER_SCRIPT = HYPR_SCRIPTS .. "/wallpaperdaemon.sh"
AUDIO_SCRIPT = HYPR_SCRIPTS .. "/audiocontrol.sh"
MEDIA_SCRIPT = HYPR_SCRIPTS .. "/mediacontrol.sh"

--############################
--## ENVIRONMENT VARIABLES ###
--############################

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

--####################
--## LOOK AND FEEL ###
--####################

-- https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 5,

        border_size = 2,

        -- https://wiki.hypr.land/configuring/core/config-options/#variable-types for info about colors
        col = {
            active_border = { colors = { "rgb(800020)", "rgb(ff3369)", "rgb(800020)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding = 25,
        rounding_power = 5,

        -- Change transparency of focused and unfocused windows
        active_opacity = 1.0,
        inactive_opacity = 1,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = "rgba(1a1a1aee)",
        },

        -- https://wiki.hypr.land/configuring/core/config-options/#blur
        blur = {
            enabled = true,
            size = 1,
            passes = 5,
            vibrancy = 0.1696,
        },
    },
})

hl.bind("ALT + Tab", hl.dsp.exec_cmd("snappy-switcher next"))

-- кривые: отскок, пружина, резкий старт, "втягивание"
hl.curve("bounce", { type = "bezier", points = { { 0.34, 1.56 }, { 0.64, 1 } } })
hl.curve("overshot", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.1 } } })
hl.curve("snappy", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("smooth", { type = "bezier", points = { { 0.25, 0.1 }, { 0.25, 1 } } })
hl.curve("suck", { type = "bezier", points = { { 0.36, 0 }, { 0.66, -0.56 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })

-- окна вылетают с отскоком, закрываются втягиваясь
hl.animation({ leaf = "borderangle", enabled = true, speed = 60, bezier = "linear", style = "loop" })
--ДЛЯ СЛАБОГО ПК ИЛИ НОУТБУКА: hl.animation({ leaf = "borderangle", enabled = false })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "bounce", style = "popin 50%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "suck", style = "popin 60%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "overshot" })

-- воркспейсы как свайп в тиктоке, по вертикали
hl.animation({ leaf = "workspaces", enabled = true, speed = 7, bezier = "snappy", style = "slidefadevert 25%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 6, bezier = "bounce", style = "slidefadevert 30%" })

-- лаунчер, уведомления, панели
hl.animation({ leaf = "layersIn", enabled = true, speed = 5, bezier = "bounce", style = "popin 80%" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 4, bezier = "suck", style = "popin 80%" })

-- фейды и рамка
hl.animation({ leaf = "fadeIn", enabled = true, speed = 5, bezier = "smooth" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "fadeSwitch", enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "border", enabled = true, speed = 10, bezier = "smooth" })

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })

hl.window_rule({
    match = { class = "^(gemini-popup)$" },
    float = true,
    size = "200 200",
    center = true,
})

hl.window_rule({
    match = { initial_class = "^(yazi-float)$" },
    float = true,
    size = "700 400",
    center = true,
})

hl.window_rule({
    match = { class = "^(vlc)$" },
    float = true,
})

hl.window_rule({
    match = { class = "^(feh)$" },
    float = true,
    size = "800 600",
})

hl.window_rule({
    match = { initial_class = "^(feh)$" },
    center = true,
})

hl.window_rule({
    match = { class = "^(Audacious)$" },
    float = true,
    opacity = "0.90 0.65",
})

hl.window_rule({
    match = { class = "^(vesktop)$" },
    opacity = "0.90 0.65",
    tag = "+hyprglass_theme_dark",
})

hl.window_rule({
    match = { class = "^(YandexMusic)$" },
    opacity = "0.75 0.55",
})

hl.window_rule({
    match = { class = "^(rofi)$" },
    opacity = "0.75 0.55",
})

hl.window_rule({
    match = { class = "^(steam)$" },
    opacity = "0.75 0.55",
})

hl.window_rule({
    match = { class = "^(Thunar)$" },
    opacity = "0.85 override 0.55 override",
})

hl.window_rule({
    match = { class = "^(xdg-desktop-portal-gtk)$" },
    opacity = "0.85 0.55",
})

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    dwindle = {
        -- pseudotile = true # Master switch for pseudotiling. Enabling is bound to mainMod + P in the keybinds section below
        preserve_split = true, -- You probably want this
    },
    master = {
        new_status = "master",
    },
    misc = {
        force_default_wallpaper = -1, -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo = true, -- If true disables the random hyprland logo / anime girl background. :(
        vrr = 0,
    },
    input = {
        kb_layout = "us,ru",
        kb_variant = "",
        kb_model = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules = "",

        follow_mouse = 1,

        sensitivity = -0.1, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
            tap_to_click = true,
            clickfinger_behavior = true,
        },
        -- follow_mouse = 2,
        -- swallow_focus_click = true, -- проверь точное имя через hyprctl descriptions
    },
    gestures = {
        --gesture = 4, pinchout, float
        --gesture = 4, pinchin, exec, wofi -show drun
    },
})

-- https://wiki.hypr.land/configuring/core/gestures/
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 3, direction = "up", action = "fullscreen" })
hl.gesture({ fingers = 3, direction = "down", action = "fullscreen" })

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
hl.device({
    name = "epic-mouse-v1",
    sensitivity = -0.5,
})

-- Joy-Con указка: flat-акселерация, иначе мелкие дельты (1 px) получают
-- другой коэффициент, чем крупные, и курсор идёт рывками.
hl.device({
    name = "joy-con-pointer",
    accel_profile = "flat",
    sensitivity = 0.0,
})

--##################
--## KEYBINDINGS ###
--##################

require("keybind")
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(MEDIA_SCRIPT))
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd(wallpaper))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("systemctl poweroff"))
hl.bind(mainMod .. " + Z", hl.dsp.exec_cmd(spotify))

--##############################
--## WINDOWS AND WORKSPACES ###
--##############################

-- See https://wiki.hypr.land/configuring/core/rules/
-- Example windowrule v1
-- hl.window_rule({ match = { class = "^(kitty)$" }, float = true })

-- Ignore maximize requests from apps. You'll probably like this.
hl.window_rule({
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name = "linux-gremlin",
    match = { title = "ilgwg_desktop_gremlins.py" },
    no_blur = true,
    no_shadow = true,
    border_size = 0,
    pin = true,
})

hl.window_rule({
    name = "buenodrun",
    match = { title = "buenodrun" },
    no_blur = true,
    no_shadow = true,
    border_size = 0,
    pin = true,
})

hl.window_rule({
    name = "start",
    match = { title = "start" },
    border_size = 0,
    pin = true,
    move = "5 480",
})

--windowrule = match:class ^(naga_script)$, float true
--windowrule = match:class ^(naga_script)$, size 600 400
--windowrule = match:class ^(naga_script)$, move 100 100
--layerrule = animation slide top, quickshell

--layerrule = xray 1, match:namespace ^(quickshell)$

--layerrule = blur on, match:namespace ^(rofi)$
--layerrule = ignore_alpha 0.04, match:namespace ^(rofi)$

hl.layer_rule({
    match = { namespace = "^(waybar)$" },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.04,
})

hl.layer_rule({
    match = { namespace = "swaync-control-center" },
    blur = true,
    ignore_alpha = 0.0,
})

hl.layer_rule({
    match = { namespace = "swaync-notification-window" },
    blur = true,
    ignore_alpha = 0.0,
})

hl.layer_rule({
    match = { namespace = "hyprshot" },
    blur = false,
    animation = "on",
})

--layerrule = noblur, match:namespace ^(quickshell)$

--windowrule = match:class ^($browser)$, workspace 4
--windowrule = match:class ^(cava)$, workspace 4
--windowrule = match:class ^(cmatrix)$, workspace 4
--windowrule = match:class ^(ttyclock)$, workspace 4

--exec-once = /usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1  -> moved to hyprland.start

-- hyprglass settings (original .conf block kept as reference; plugin-loaded above):
--   plugin { hyprglass { enabled = true, ... } }
-- The Lua API exposes plugin options via hl.plugin.<name>(...) — wire up per the plugin's docs.
--   hl.plugin.hyprglass({ ... })
-- hyprwalk: same story, plus a bind:
--   hl.bind(mainMod .. " + grave", hl.dsp.exec_cmd("hyprwalk:toggle"))

hl.bind("SUPER + grave", function()
    hl.plugin.hyprwalk.toggle()
end)
--    hl.dsp.exec_cmd("hyprwalk:toggle"))

-- Hyperwidgets: native blur under desktop widgets
hl.layer_rule({
    match = { namespace = "^(hyperwidgets-.*)$" },
    blur = true,
    ignore_alpha = 0.04,
})

--################
--## AUTOSTART ###
--################

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
-- hl.on("hyprland.start", function() ... end)
hl.on("hyprland.start", function()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("waybar -c ~/.config/waybar/config.jsonc")
    hl.exec_cmd("xdg-desktop-portal-hyprland &")
    hl.exec_cmd("xdg-desktop-portal-gtk &")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP=Hyprland")
--  hl.exec_cmd("env LD_PRELOAD=~/.config/hypr/xfce_stub.so GDK_BACKEND=wayland xfdesktop -D &")
    hl.exec_cmd("env LD_PRELOAD=$HOME/.config/hypr/xfce_stub.so GDK_BACKEND=wayland xfdesktop -D & ")   
--  hl.dispatch(hl.dsp.exec_cmd("/home/xsaddy/.config/hypr/scripts/wp-aft-xfd.sh"))
--  hl.exec_cmd("sh -c 'sleep 10 && /home/xsaddy/.config/hypr/scripts/wp-aft-xfd.sh'")
    hl.exec_cmd("waypaper --restore")
    hl.exec_cmd("/home/xsaddy/CHOOM/Purah/start-purah.sh")
    hl.exec_cmd("snappy-switcher --daemon")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("sh -c 'sleep 5 && /home/xsaddy/.config/hypr/Snowhush-x86_64.AppImage'")
    hl.exec_cmd("sh -c 'sleep 10 && /home/xsaddy/.config/hypr/scripts/wp-aft-xfd.sh'")
    hl.exec_cmd("/home/xsaddy/dotfiles/hyprland/.config/hypr/HyprAudioBorder-0.1.22-performance/build/hypr_audio_border.so")
end)
