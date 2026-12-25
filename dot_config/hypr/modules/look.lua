-- ============================================================================
--  Look & feel  (from modules/general.conf)
--  Wiki: https://wiki.hypr.land/Configuring/Basics/Variables/
--        https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
--  Shadow + wallpaper flag are per-host — see modules/machine.lua
--  (M.shadow, M.wallpaper).
-- ============================================================================

local M = require("modules.machine")

-- ---- general (https://wiki.hypr.land/Configuring/Basics/Variables/#general) ----
hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,
        col = {
            active_border   = { colors = { "rgba(33ccffee)", "rgba(00ff99ee)" }, angle = 45 },
            inactive_border = "rgba(595959aa)",
        },
        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },
})

-- ---- decoration (shadow is per-host) ----
hl.config({
    decoration = {
        rounding         = 10,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = M.shadow,
        blur = {
            enabled  = true,
            size     = 3,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },
})

-- ---- animations (new API: hl.curve / hl.animation) ----
hl.config({ animations = { enabled = true } })

-- user's custom bezier (was: `bezier = myBezier, 0.05, 0.9, 0.1, 1.05`)
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

-- user's animations (were `animation = <leaf>, 1, <speed>, <curve>[, style]`)
hl.animation({ leaf = "windows",     enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",      enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",        enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 6,  bezier = "default" })

-- ---- layouts ----
hl.config({
    dwindle = {
        preserve_split = true, -- you probably want this
    },
})

hl.config({
    master = {
        new_status = "master",
    },
})

-- ---- misc (wallpaper flag is per-host) ----
hl.config({
    misc = {
        force_default_wallpaper = M.wallpaper, -- -1 keep default; 0/1 disable mascot
        disable_hyprland_logo   = false,
    },
})

-- ---- render / colour management ----------------------------------------------
-- Hyprland 0.57 regression (upstream #16674): with cm_auto_hdr = 1 (default),
-- an HDR-capable output advertises HDR as the *preferred* image description to
-- any fullscreen surface. Chromium/Electron (e.g. t3code) follow it and output
-- HDR for plain SDR content, so the compositor modesets SDR -> HDR on fullscreen
-- and back on exit: the panel blinks and brightness/colour look off.
-- Upstream fix (#16976, merged 2026-12-11, cm_auto_hdr=3/4 / prefer_hdr) is not
-- in 0.57.2 yet; until then disable auto-HDR switching globally.
-- Revisit after upgrading Hyprland: dropping to 0 also disables auto-HDR for
-- real HDR video (mpv), where cm_auto_hdr = 1 will be the right value again.
hl.config({
    render = {
        cm_auto_hdr = 0, -- no automatic SDR<->HDR modeset on fullscreen
    },
})
