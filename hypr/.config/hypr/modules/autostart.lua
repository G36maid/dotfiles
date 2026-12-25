-- ============================================================================
--  Autostart  (from modules/autostart.conf)
--  Wiki: https://wiki.hypr.land/Configuring/Basics/Autostart/
--
--  hypridle is started here via exec-once (NOT the systemd user service):
--  hosts not launched through UWSM never start graphical-session.target,
--  so the shipped hypridle.service would never launch. exec-once works in
--  both modes (plain tty login and UWSM), so it stays the method here.
--
--  hyprlang `exec-once = cmd` -> hl.exec_cmd("cmd") inside an
--  hl.on("hyprland.start") hook.
-- ============================================================================

hl.on("hyprland.start", function()
    -- idle / lock daemon
    hl.exec_cmd("hypridle")

    -- bar + wallpaper + browser + terminal
    -- firefox (the resident memory hog) goes through `uwsm app` for a
    -- dedicated systemd scope: an OOM kill then takes down only firefox,
    -- not the whole desktop unit — see modules/binds.lua.
    hl.exec_cmd("hyprpaper & waybar")
    hl.exec_cmd("kitty & uwsm app -- firefox")

    -- tray / system applets
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("blueman-applet")

    -- input method
    hl.exec_cmd("fcitx5 --replace -d")

    -- cursor theme (was `exec-once = hyprctl setcursor Adwaita 24`)
    hl.exec_cmd("hyprctl setcursor Adwaita 24")
end)
