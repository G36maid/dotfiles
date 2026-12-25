-- ============================================================================
--  Keybindings  (from modules/binds.conf)
--  Wiki: https://wiki.hypr.land/Configuring/Basics/Binds/
--        https://wiki.hypr.land/Configuring/Basics/Dispatchers/  (hl.dsp.* surface)
--  Per-host: screenshot key + machine-specific exec binds — see
--  modules/machine.lua (M.screenshot_key, M.extra_binds).
-- ============================================================================

local M = require("modules.machine")

-- App-launching binds go through uwsm: each app gets its own systemd scope
-- (app-*.scope), so when the OOM killer kills one app, only that app dies —
-- not the whole wayland-wm@hyprland.desktop.service unit (OOMPolicy=stop).
-- Apps picked in wofi share wofi's scope (wofi exits after exec, children
-- stay in the scope). kitty is exempt: it already puts every window in its
-- own kitty-*.scope.
local terminal    = "kitty"
local fileManager = "uwsm-app -- dolphin"
local menu        = "uwsm-app -- wofi --show drun"
local mainMod     = "SUPER"

-- ---- apps / window ops ----
hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())       -- dwindle
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle
hl.bind(mainMod .. " + K", hl.dsp.layout("swapsplit"))   -- dwindle

hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("uwsm-app -- firefox"))
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen())

-- ---- machine-specific exec binds (e.g. laptop: hyprlock + keyboard backlight) ----
for _, b in ipairs(M.extra_binds) do
    hl.bind(b.mod .. " + " .. b.key, hl.dsp.exec_cmd(b.cmd))
end

-- ---- reload services (Super+B family) ----
hl.bind(mainMod .. " + B",         hl.dsp.exec_cmd("killall -SIGUSR2 waybar"))                 -- hot-reload waybar
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("hyprctl reload"))                          -- reload hyprland config
hl.bind(mainMod .. " + CTRL + B",  hl.dsp.exec_cmd("killall hyprpaper && hyprpaper &disown"))  -- restart hyprpaper

-- ---- gaming: independent window-state keys ----
-- N = center, G = reliable float-toggle sandwich (F on → float toggle → F off;
-- works around Unity's FIXED_SIZE hint re-floating on plain toggle), F = fullscreen
hl.bind(mainMod .. " + N", hl.dsp.window.center())
hl.bind(mainMod .. " + G", function()
    hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
    hl.timer(function()
        hl.dispatch(hl.dsp.window.float({ action = "toggle" }))
        hl.timer(function()
            hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
        end, { timeout = 50, type = "oneshot" })
    end, { timeout = 50, type = "oneshot" })
end)

-- ---- workspace cycle + Tab ----
hl.config({ binds = { allow_workspace_cycles = true } })
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "m+1" }))

-- ---- focus (arrows) ----
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- ---- swap window (Super+SHIFT+arrows; were `bindd` with descriptions) ----
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.swap({ direction = "l" }), { description = "Swap window to the left" })
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.swap({ direction = "r" }), { description = "Swap window to the right" })
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.swap({ direction = "u" }), { description = "Swap window up" })
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.swap({ direction = "d" }), { description = "Swap window down" })

-- ---- workspaces 1-10 + move-window-silent ----
for i = 1, 10 do
    local key = i % 10 -- 10 -> key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    -- was `movetoworkspacesilent` (move without following) -> follow = false
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- ---- mouse: workspace scroll + drag/resize ----
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-- ---- laptop multimedia (were `bindel`: repeat + locked) ----
-- `bindel` flag `e` = repeat; holding the key ramps volume/brightness continuously.
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"),    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),    { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s 10%+"),                         { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 10%-"),                         { locked = true, repeating = true })

-- ---- media keys (were `bindl`: locked) ----
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

-- ---- screenshots (hyprshot): key is per-host (PRINT / F11 / ...) ----
local screenshot_key = M.screenshot_key
hl.bind(mainMod .. " + " .. screenshot_key,         hl.dsp.exec_cmd("hyprshot -m window"))
hl.bind(screenshot_key,                             hl.dsp.exec_cmd("hyprshot -m output"))
hl.bind(mainMod .. " + SHIFT + " .. screenshot_key, hl.dsp.exec_cmd("hyprshot -m region"))
