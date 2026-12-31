-- Environment variables, see https://wiki.hypr.land/configuring/core/environment-variables/
-- Toolkit backends (SDL, QT, ozone) are set in configuration.nix

hl.env("XCURSOR_SIZE", "24")

-- XDG specifications
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
