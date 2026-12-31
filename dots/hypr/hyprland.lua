-- Docs: https://wiki.hypr.land/configuring/
-- Check changes with: Hyprland --verify-config -c ~/.config/hypr/hyprland.lua

require("env")

-- =========================================================================================================
-- ------------
-- | MONITORS |
-- ------------

-- Both are written by nwg-displays
require("monitors")
require("workspaces")


-- =========================================================================================================
-- -------------
-- | AUTOSTART |
-- -------------

local restart_waybar = "pkill waybar; waybar &"

-- Runs once per session
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

    -- Keyring: on a bare-TTY login (no display manager) pam_gnome_keyring unlocks the login
    -- keyring but never claims org.freedesktop.secrets on the session bus. Promote that already
    -- unlocked daemon here so apps (chromium, pgadmin, ...) get secrets instead of a fresh, locked
    -- daemon that pops a manual password prompt. Runs first so it wins before any secrets request.
    hl.exec_cmd("gnome-keyring-daemon --start --components=secrets")

    hl.exec_cmd(restart_waybar)
    hl.exec_cmd("mako")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("wl-paste --watch cliphist store")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("sleep 1; /home/denast/.config/hypr/randomize-wallpapers.sh")
    hl.exec_cmd("hyprsunset") -- blue light filter

    hl.exec_cmd("kitty sh -c 'sleep 1 && clear && pfetch; fish'", { workspace = "1 silent" })
    hl.exec_cmd("kitty btop", { workspace = "11 silent" })
    hl.exec_cmd("discord", { workspace = "5 silent" })
    hl.exec_cmd("Telegram", { workspace = "5 silent" })
    hl.exec_cmd("slack", { workspace = "5 silent" })
    hl.exec_cmd("librewolf", { workspace = "2 silent" })

    hl.exec_cmd([[sleep 1 && hyprctl dispatch 'hl.dsp.focus({ workspace = "1" })']])

    -- Make the external monitor the XWayland primary output (kept up to date on hotplug)
    hl.exec_cmd("/home/denast/.config/hypr/xwayland-primary.sh")

    -- This is supposed to fix clipboard with Wine
    hl.exec_cmd([[wl-paste -t text -w sh -c 'v=$(cat); cmp -s <(xclip -selection clipboard -o)  <<< "$v" || xclip -selection clipboard <<< "$v"']])

    -- Polkit (used for authentification in gui apps)
    hl.exec_cmd("lxqt-policykit-agent")

    -- My dunst install is semi-broken and doesn't start up automatically
    -- normally this shit is not needed:
    hl.exec_cmd("systemctl --user start dunst")

    -- Touchpad gestures
    hl.exec_cmd("fusuma")

    -- Personal Knowledge Base
    hl.exec_cmd("OBSIDIAN_USE_WAYLAND=1 obsidian -enable-features=UseOzonePlatform -ozone-platform=wayland")

    -- Backend for walker - the application laucher
    hl.exec_cmd("elephant")
    hl.exec_cmd("walker --gapplication-service")

    -- Cli daemon to control music playback with MPRIS - used for waybar
    hl.exec_cmd("playerctld")

    -- Time tracker
    hl.exec_cmd("aw-qt")

    -- mullvad gui
    hl.exec_cmd("mullvad-vpn")
end)

-- Restart waybar on config reload. This event also fires while the session is still starting,
-- when there are no monitors yet; hyprland.start above covers that case.
hl.on("config.reloaded", function()
    if #hl.get_monitors() > 0 then
        hl.exec_cmd(restart_waybar)
    end
end)


-- =========================================================================================================
-- ----------------
-- | INPUTS SETUP |
-- ----------------

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_variant = "",
        kb_model   = "",
        kb_options = "grp:alt_shift_toggle",
        kb_rules   = "",

        follow_mouse = 1,
        numlock_by_default = true,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.device({ name = "logitech-mx-ergo-1", sensitivity = -0.4 })
hl.device({ name = "wireless-controller-touchpad", enabled = false })
hl.device({ name = "elan1201:00-04f3:3098-touchpad", enabled = true })


-- =========================================================================================================
-- -------------
-- | EYE CANDY |
-- -------------

local purple = "rgb(BD93F9)"
local comment = "rgb(6272A4)"

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,
        col = {
            active_border   = purple,
            inactive_border = "rgba(595959aa)",
        },
        layout = "dwindle",
    },

    misc = {
        disable_hyprland_logo = true,
    },

    decoration = {
        rounding = 0,

        shadow = {
            enabled      = true,
            range        = 10,
            render_power = 3,
            color        = "rgba(1a1a1aee)",
        },

        blur = {
            enabled           = true,
            size              = 7,
            passes            = 4,
            new_optimizations = true,
        },
    },

    group = {
        col = {
            border_active          = purple,
            border_inactive        = comment,
            border_locked_active   = purple,
            border_locked_inactive = comment,
        },
        groupbar = {
            font_size = 12,
            col = {
                active          = purple,
                inactive        = comment,
                locked_active   = purple,
                locked_inactive = comment,
            },
            render_titles = true,
            gradients     = true,
            gaps_in       = 0,
            gaps_out      = 0,
        },
    },

    dwindle = {
        force_split    = 0,
        preserve_split = true,
    },

    animations = {
        enabled = true,
    },

    debug = {
        full_cm_proto = true,
    },
})

hl.curve("myBezier", { type = "bezier", points = { { 0.10, 0.9 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 7,  bezier = "myBezier", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7,  bezier = "myBezier", style = "slide" })
hl.animation({ leaf = "border",     enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6,  bezier = "default" })


-- =========================================================================================================
-- ----------------
-- | WINDOW RULES |
-- ----------------

-- Ignore client-side maximize requests. On a tiling setup these are never wanted, and
-- kitty >=0.49 persists a "maximized" window-state in ~/.cache/kitty/main.json and replays
-- it on every launch, which made new terminals cover the workspace instead of tiling.
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- This replicates "no gaps when only" from i3
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]", gaps_out = 0, gaps_in = 0 })
hl.window_rule({ match = { float = false, workspace = "w[tv1]" }, border_size = 0, rounding = 0 })
hl.window_rule({ match = { float = false, workspace = "f[1]" }, border_size = 0 })

hl.window_rule({ match = { class = "org.pulseaudio.pavucontrol" }, float = true, size = { 600, 600 } })
hl.window_rule({ match = { initial_title = "Picture-in-Picture" }, float = true, size = { 600, 337 } })

for _, class in ipairs({
    ".blueman-manager-wrapped",
    "piper",
    "blueman-manager",
    "nm-connection-editor",
    "chromium",
    "thunar",
    "QjackCtl",
}) do
    hl.window_rule({ match = { class = class }, float = true })
end

for _, title in ipairs({
    "btop",
    "update-sys",
    "Authentication Required",
    "Extension: (Kagi Search for Firefox) - — Mozilla Firefox",
}) do
    hl.window_rule({ match = { title = title }, float = true })
end

-- rules below would make the specific app transparent
hl.window_rule({ match = { class = "kitty" }, opacity = "0.8 0.8" })
hl.window_rule({ match = { class = "kitty", title = "update-sys" }, animation = "popin" })
hl.window_rule({ match = { class = "thunar" }, animation = "popin", opacity = "0.8 0.8" })
hl.window_rule({ match = { class = "chromium" }, animation = "popin" })

hl.window_rule({ match = { title = "Steam" }, workspace = "4 silent" })
hl.window_rule({ match = { class = "Telegram" }, workspace = "5" })
hl.window_rule({ match = { class = "webcord" }, workspace = "5 silent" })
hl.window_rule({ match = { class = "discord" }, workspace = "5 silent" })
hl.window_rule({ match = { class = "vesktop" }, workspace = "5 silent" })
hl.window_rule({ match = { class = "(md.obsidian.)?[Oo]bsidian" }, workspace = "10 silent" })

-- Bunch of shit that is supposed to make window sharing suddenly work
hl.window_rule({
    match = { class = "xwaylandvideobridge" },
    opacity = "0.0 override 0.0 override",
    no_anim = true,
    no_focus = true,
    no_initial_focus = true,
})


-- =========================================================================================================
-- ------------
-- | KEYBINDS |
-- ------------

local main = "SUPER + "
local shift = "SUPER + SHIFT + "
local ctrl = "SUPER + CTRL + "
local exec = hl.dsp.exec_cmd

hl.bind(main .. "RETURN", exec("kitty"))
hl.bind(shift .. "RETURN", exec("kitty", { float = true, size = "1000 600", center = true }))
hl.bind(shift .. "Q", hl.dsp.window.close())
hl.bind(shift .. "X", exec("systemctl suspend"))
hl.bind(main .. "V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(shift .. "Y", hl.dsp.window.pin()) -- Pin floating window across workspaces
hl.bind(main .. "F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
-- toggle the opacity window rules off for just the focused window (see window rules section)
hl.bind("SUPER + CTRL + SHIFT + T", hl.dsp.window.set_prop({ prop = "opaque", value = "toggle" }))
hl.bind(shift .. "N", exec("bash /home/denast/.config/hypr/screensaver.sh"))
-- hl.bind(shift .. "M", exec("bash /home/denast/.config/hypr/monitor-setup.sh"))

hl.bind(shift .. "R", exec("hyprctl reload"))

hl.bind(main .. "D", exec("walker")) -- Show the graphical app launcher
hl.bind(shift .. "E", exec("thunar")) -- Show the graphical file browser

-- screenshots 1) with crop 2) full screen
hl.bind(main .. "Print", exec("swappyfile=$(hyprshot -m region --freeze --silent -o ~/Pictures/screenshots -- echo); swappy -f $swappyfile -o $swappyfile"))
hl.bind(shift .. "Print", exec("swappyfile=$(hyprshot -m output --silent -o ~/Pictures/screenshots -- echo); swappy -f $swappyfile -o $swappyfile"))

hl.bind(main .. "Y", hl.dsp.layout("togglesplit"), { description = "toggle split" })

hl.bind("XF86MonBrightnessUp", exec("brightnessctl set 5%+"), { repeating = true })
hl.bind("XF86MonBrightnessDown", exec("brightnessctl set 5%-"), { repeating = true })

-- Used to focus floats
hl.bind(main .. "Tab", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- HJKL: SUPER moves focus, SUPER + SHIFT moves the window, SUPER + CTRL resizes it
for key, d in pairs({
    H = { dir = "left",  x = -30, y = 0 },
    L = { dir = "right", x = 30,  y = 0 },
    K = { dir = "up",    x = 0,   y = -30 },
    J = { dir = "down",  x = 0,   y = 30 },
}) do
    hl.bind(main .. key, hl.dsp.focus({ direction = d.dir }))
    hl.bind(shift .. key, hl.dsp.window.move({ direction = d.dir }))
    hl.bind(ctrl .. key, hl.dsp.window.resize({ x = d.x, y = d.y, relative = true }), { repeating = true })
end

-- Precise movement useful for floats
hl.bind(main .. "left",  hl.dsp.window.move({ x = -40, y = 0, relative = true }), { repeating = true })
hl.bind(main .. "right", hl.dsp.window.move({ x = 40, y = 0, relative = true }), { repeating = true })
hl.bind(main .. "up",    hl.dsp.window.move({ x = 0, y = -40, relative = true }), { repeating = true })
hl.bind(main .. "down",  hl.dsp.window.move({ x = 0, y = 40, relative = true }), { repeating = true })

-- SUPER switches workspace, SUPER + SHIFT moves the active window there
local workspace_keys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "O", "P", "I" }
for ws, key in ipairs(workspace_keys) do
    hl.bind(main .. key, hl.dsp.focus({ workspace = tostring(ws) }))
    hl.bind(shift .. key, hl.dsp.window.move({ workspace = tostring(ws) }))
end

-- Switch to left/right workspace
hl.bind(main .. "A", hl.dsp.focus({ workspace = "m-1" }))
hl.bind(main .. "S", hl.dsp.focus({ workspace = "m+1" }))

-- toggles window into i3-style tabbed mode
hl.bind(shift .. "W", hl.dsp.group.toggle())

-- Switch to left/right tab of tabbed mode
hl.bind(shift .. "A", hl.dsp.group.prev())
hl.bind(shift .. "S", hl.dsp.group.next())

-- Scroll through existing workspaces with SUPER + scroll
hl.bind(main .. "mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(main .. "mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with SUPER + LMB/RMB and dragging
hl.bind(main .. "mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(main .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

require("media-binds")
