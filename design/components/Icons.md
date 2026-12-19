100 icons drawn on an 11 × 11 dot grid, the same dot language as the numerals and the status light.

- Source of truth: `assets/Icons/icons.json`, `{ "grid": 11, "icons": { "<name>": ["#....", ...11 rows] } }`, `#` = lit dot. The widget ships the same table as `Icons.js` and draws it on a `Canvas`.
- Sizes: 22 px (2 px pitch, dots 1.6 px), 33 px, 44 px. Never scale to a non-multiple: dots blur.
- Colour: `ink`, or `dim` for secondary. Never `signal`, except `fault`, `shield-alert` and `warning` when they stand for a live fault.
- Groups: Navigation and actions (26), Network and VPN (23), Status (14), Data (14), Files and people (12), System (11).
- Use the 3 status icons (`dot-ok`, `ring-off`, `ring-wait`, `fault`) as the StatusLED shapes; everything else is for buttons, rows and menus.
- Honest note: at 11 dots some shapes are approximations (`wifi`, `route`, `edit`, `gauge`, `refresh`). Prefer `shield`, `globe`, `server` and `chart-line` first; revisit the weak ones at 44 px.
