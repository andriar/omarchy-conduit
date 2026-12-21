# Using Conduit

## The theme

`./conduit install theme` copies the palette, the `shell.toml`, three generated wallpapers, the app icon set "Conduit Dot", the folder icon theme `ConduitDot` and a theme hook into your Omarchy config, then applies the theme.

- **Why a hook?** Omarchy resets the GTK and Qt icon theme to Adwaita on every theme switch. The hook `20-conduit-dot-icons` puts ConduitDot back, only while Conduit Dot is the active theme.
- **What `shell.toml` does:** filled controls (no borders), a 1 px popup frame at 12 % white, popup padding 18, base font 13. Edit `~/.config/omarchy/themes/conduit-dot/shell.toml` to tune it, then `omarchy theme set "Conduit Dot"`.
- **Wallpapers** are generated, not photographs: `tools/gen_wall.py` in the theme repo draws them as SVG on the 48 px dot grid.
- **Revert:** `omarchy theme set "<other theme>"`, then `./conduit uninstall theme` to remove the files.

## Widgets

The plugins read their colours from the active Omarchy theme, so they follow any theme; they look intended under Conduit Dot. Open the popup with the bar icon, or `omarchy-shell io.github.andriar.conduit-vpn toggle` (and the same with `-tunnel` or `-sony-headphones`).

After updating a plugin, restart the shell (`omarchy-restart-shell`): hot reload of plugin changes is not reliable.

## Adding a new Conduit repo

1. Build the plugin following `docs/PLUGIN-RULES.md`. Copy the shared kit (`Conduit*.qml`, `Glyphs.js`, `ui.lock`) from the VPN repo with its `scripts/sync-ui.sh`.
2. Use only tokens from [`tokens.json`](https://github.com/andriar/conduit-design-system/blob/main/tokens.json) in the design system repo; one solid element per view; no outlines except the focus ring.
3. Add the repo to `repos.json` and run `bash tests/conduit.test.sh`.

## Keeping the kit in sync

The kit is pinned by `ui.lock` (a version number plus the file list). Changing any `Conduit*.qml` in the VPN repo means bumping the version with `scripts/ui-lock.sh <n>`; the other repos then run `scripts/sync-ui.sh`. The current kit is version 4: ConduitButton (pill), ConduitSwitch, ConduitField, ConduitStatusLED, ConduitDotMatrix, ConduitDotNumeral, ConduitDotIcon, plus `Glyphs.js`.

### Sony Headphones

`./conduit install sony` adds the widget; it also needs the `sonyeq` command (`pipx install git+https://github.com/andriar/sony-headphones-linux`) and a paired Sony headset. Close the phone app while you use it: the headset takes one control client at a time.

## The window look (optional)

`./conduit look on` gives Hyprland the Conduit Dot window look: 4/8 px gaps, a 1 px border, square corners and short ease-out motion (`look/hyprland.lua`).
It asks first, copies one file to `~/.config/hypr/conduit-look.lua` and adds one line to `~/.config/hypr/looknfeel.lua` (a backup stays next to it).
`./conduit look off` removes both and puts the file back exactly as it was. `./conduit look status` tells you which it is.
It lives here and not in the theme because Omarchy drops `*.lua` from themes installed from a repository, for good reason.
