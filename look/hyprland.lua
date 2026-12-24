-- Conduit Dot window look for Hyprland. Opt-in: `conduit look on` copies this to ~/.config/hypr/conduit-look.lua
-- and adds one line to ~/.config/hypr/looknfeel.lua. `conduit look off` removes both.
-- Colours are not set here: the theme already derives the border colours from colors.toml.
--
-- Philosophy (conduit-design-system, FOUNDATION.md): precision, surfaces not outlines, motion in short whole ticks.
--   gaps      small and even, so windows read as tiles on one grid
--   border    1 px hairline; the focused window is the only bright one
--   rounding  0: a window is a rectangle, not a pill
--   motion    ease-out only, short, no scale-up from nothing, no bounce
hl.config({
  general = { gaps_in = 4, gaps_out = 8, border_size = 1 },
  decoration = { rounding = 0, dim_inactive = false },
})

hl.curve("conduitOut", { type = "bezier", points = { { 0.2, 0 }, { 0, 1 } } })
hl.animation({ leaf = "border", enabled = true, speed = 2, bezier = "conduitOut" })
hl.animation({ leaf = "windows", enabled = true, speed = 2, bezier = "conduitOut" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2, bezier = "conduitOut", style = "popin 97%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1, bezier = "conduitOut", style = "popin 97%" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 2, bezier = "conduitOut", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1, bezier = "conduitOut", style = "fade" })
