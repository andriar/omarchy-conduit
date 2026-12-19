# Conduit Dot

Conduit's design language, rebuilt around one idea borrowed from Nothing's phones: **the dot is the signature**. Headline numbers, status lights, the bar icon and the texture of charts are drawn on a 6 px grid of round dots, in black, white and one red. Everything that must be read exactly (chart lines, axes, text) stays precise.

It replaces the old Conduit rules (quiet, theme-native, one filled button) with a stricter set. It keeps the parts that were right: tokens come from the Omarchy theme, one main action per view, destructive actions apart, say what went wrong and what to do.

## Principles

1. **Dots are the signature, not the law.** Use dots for what is a *state or a headline*: the hero number, the status light, the bar icon, the texture under a chart, gridlines, busy states. Use precise vector (a real line, real text) for what is *read exactly*: the chart line, axes, tooltips, body text. Test: if someone must read a value or a trend off it, it is precise; if it only has to say "ok / fault / this big", it is dots. No gradients, no shadows, no blobs.
2. **Black, white, and one red.** `ink` on `ground`, `dim` for the rest. `signal` appears on exactly three things: the fault status light, the chart's lost-sample band and restart marks, and the single dot of a fault banner. Never on text, numbers, buttons or filled areas, so when red shows up the eye goes there. Never for "warning", "slow" or decoration.
3. **State is never colour alone.** Every state also has its own shape: lit dot = ok, ring = off, dashed ring = waiting, dot with a halo = fault. Red text always has a red dot beside it.
4. **One glance, one number.** A row shows at most one latency figure. A view leads with one big dot numeral (8 px pitch, 56 px high); everything else supports it.
5. **Six is the unit.** Sizes, gaps and chart widths are multiples of `dot-pitch` (6 px). The popup is 64 dots wide, rows are 10 dots high.
6. **Two kinds of motion.** Dot content (numeral, status light, chart) changes in whole steps of `t-tick` (120 ms), like a display refreshing, never eased. UI geometry (rows, buttons, switch, views) uses short ease-out transitions, 80-180 ms, nothing over 300 ms. With Reduce Motion nothing animates. Details in *Motion and interaction*.
7. **Surfaces, not outlines.** Controls are soft `ink` fills (7 to 24 %), never borders. The only ring is a 1 px `ink` ring on the field that has keyboard focus. One solid element per view: the primary pill button. A selected range is a stronger tint. Danger actions look like secondary ones, sit apart, and ask twice.

## Colour

Two themes, same roles. The hex values are the reference "Nothing" look; the widget maps the roles onto Omarchy tokens so any theme works.

| Role | Omarchy token | Reference dark / light |
|---|---|---|
| `ground` | `Commons.Color.background` | `#000000` / `#f2f2f2` |
| `ink` | `bar.foreground` | `#ffffff` / `#0a0a0a` |
| `dim` | `Qt.darker(foreground, 1.55)` | `#8c8c8c` / `#5a5a5a` |
| `dot-off` | `foreground` at 16 % | `#2b2b2b` / `#cfcfcf` |
| `signal` | `bar.urgent` | `#ff3b30` / `#d71921` |

The accent colour of the old Conduit is gone. "On" is white (or black in light), the way a lit dot is.

Setting `appearance: nothing` in the widget forces the reference values regardless of the Omarchy theme; `appearance: theme` (default) uses the table.

## Dots and charts

- Pitch 6 px, diameter 3 px; the big numeral uses an 8 px pitch and 5 px dots (`dot-pitch-hero`). Unlit dots stay faintly visible in `dot-off` wherever the matrix is the display (the numeral).
- A chart is a **line chart with dot accents**, never a bar field of dots: the line is exact, the dots are texture (see LatencyChart). A dotted fill under the line (30 % ink), dotted gridlines with the scale printed on the left (`36 MS`, `18`, `0`), a dotted red band for lost samples.
- Keep the line honest: no smoothing, no area gradients, the scale on the y axis, the latest sample marked. Time labels at the start, middle and end.
- A **lost sample** breaks the line and fills the gap with a `signal` dot field. A **restart** is a dotted `signal` rule with one dot on top.

### Numerals

Drawn from a 5 × 7 dot font at the 8 px hero pitch (88 × 56 px for two digits), one blank column between glyphs. The unlit matrix is `dot-off`, kept light enough that the lit dots read first in both themes. Glyphs needed: `0-9`, `-` (no data), `.`. Units (`MS`, `%`, `H`) are `label` text next to it, not dots. The table lives in `Dots.js` of the widget (see the DotNumeral card for the bitmaps).

## Components

| Component | Use |
|---|---|
| DotNumeral | The one big number of a view, drawn in dots. |
| LatencyChart | Latency history in the detail view: precise line, dotted texture, crosshair on hover. |
| Spark | 72 × 24 line + end dot in a list row. |
| StatusLED | State of one VPN: ok, off, waiting, fault. |
| Switch | On/off. ON is filled `ink` with a `ground` knob; OFF is a soft `ink` tint (16 %) with an `ink` knob. No outline. |
| Button | Pill, 36 px. Primary = solid `ink`; secondary = `ink` tint 10 % (hover 16 %, press 22 %). |
| Field | Single-line input, radius 12, `ink` tint 7 % (hover 10 %, focus 12 %) with a 1 px `ink` ring only while focused. |
| Stat card | Radius 16, `ink` tint 6 %, no border. |
| Range capsule | Pill track `ink` 6 %; the selected pill is `ink` 20 %. |
| Slider | A value on a line of dots, one dot per step. Unipolar or bipolar (zero dot larger). Snaps in whole steps, one write on release. |
| Equalizer columns | 5 to 10 dot columns, −10 to +10, drawn from the zero row. The curve reads at a glance. |
| Segmented | One of 2 to 4 options on a track; the selected pill slides in 140 ms. Range, mode and preset pickers. |
| Battery | Dot numeral plus ten-dot gauge. Charging blinks the next dot; low turns the dots into rings, never red. |
| Folder and file icons | 11 × 11 dots, `ink` on transparent. See Places. |
| ListRow | A VPN: LED, name, subtitle, spark, switch. Tap the row for detail. |
| BarGlyph | 9 × 11 dot shield outline in the bar: filled when connected, dim outline when idle, a red `!` inside on a fault. |

## Views

- **List.** Row = LED · name + subtitle · Spark with number · switch. Settings (the gear) moves into the detail view's header, so a row has one tap target for details and one for the switch.
- **Detail.** Header (back, name, gear) → numeral with LED → range control (15 min / 1 h / 24 h) → LatencyChart → two stat cells → latest event line → one action. The stat cells follow the selected range (`LOST · 1 H`). It must fit in 552 px (the mock is 482).
- **Connecting and rejected.** Connecting: dashed-ring LED, subtitle "Connecting...", no chart. Login rejected: fault LED, subtitle "Login rejected · check password", no chart. Neither uses red text.
- **Settings.** Fields (filled, radius 12), switch rows (44 px), then `Save & connect` (the one filled button), `Save` (soft tint), a hairline, and `Delete this VPN` (soft tint, two-step). 513 px.
- **Fault.** The same detail view. The LED gets its halo, the lost stretch becomes a red dotted band, a hairline banner with one red dot explains in one sentence, and `Reconnect now` becomes filled. Numbers and text stay `ink`.

## Motion and interaction

Two layers. **Geometry** (panels, rows, buttons, view changes) uses short ease-out transitions. **Dots** (numeral, LED, chart) change in whole ticks of `t-tick` and are never eased. In the widget every duration goes through `Style.duration()`, so it is 0 when the user turns animations off, and easing is `Easing.OutCubic` or the shell's `easeOut` bezier. Entrances take about 180 ms, exits about 120 ms. Scale starts at 0.97, never at 0.

### Element states

| Element | Hover | Pressed | Focus (keyboard) |
|---|---|---|---|
| Row | `surface` at 60 % (`a-row-hover`), fade 90 ms | `surface` 100 % + scale 0.985, 80 ms in, 120 ms out | 2 px `ink` outline, 2 px offset, instant |
| Switch | OFF tint 16 % to 24 % | knob stretches 12 to 16 px wide, 80 ms | same outline around the switch |
| Primary button | fill 88 % `ink` | fill 76 % `ink` + scale 0.97 | same outline |
| Secondary button | tint 10 % to 16 % | tint 22 % + scale 0.97 | same outline |
| Icon button (36 px hit area) | round background `ink` 6 % | 12 % + scale 0.97 | same outline, round |
| Any, disabled or busy | no hover | no press | not focusable; 45 % opacity |

A toggled switch slides its knob in 140 ms (ease-out) while the track fill fades in 120 ms. A busy switch blinks its knob in 2 ticks.

### Transitions

- **List to detail, and back.** The incoming view fades in over 180 ms, slides 12 px from the side it came from and scales 0.97 to 1. The outgoing view fades out over 120 ms. Back reverses the direction. Opening the popup itself and keyboard navigation inside it do not animate.
- **Range control.** The selected pill slides to the new segment in 140 ms; the chart redraws in 2 ticks.
- **Chart hover or keyboard focus.** The crosshair snaps to the nearest sample in whole steps, no easing. The tooltip card fades in over 90 ms and out over 120 ms.
- **Dot morph (numerals and icons).** Content made of dots never crossfades: it morphs dot by dot (see below).
- **Success.** When a reconnect succeeds, one ring grows on the LED from 12 to 24 px and fades out over 280 ms, once. No sound.

### Dot morph

Applies to every numeral (5 x 7 grid) and every icon (11 x 11 grid): `1` to `2`, play to pause, shield to shield-alert.

- Compare the old and new pattern. **Only dots whose on/off state differs animate**; unchanged dots stay still.
- A changed dot flips in 2 steps of `t-dot-flip` (60 ms): step 1 shrinks to `s-dot-flip` (0.4) in `dot-off` colour, step 2 grows back to 1 in the new state (on = `ink`, off = `dot-off`). Stepped, never eased.
- Columns start left to right, `t-dot-stagger` apart. Numerals (5 columns): 40 ms, so the last column starts at 160 ms. Icons (11 columns): stagger = min(40, 160 / (columns - 1)) ms, about 16 ms. Total is never more than `t-morph-max` (280 ms).
- **No queue.** A value that changes often (latency) must not queue morphs. A new value restarts from the dots as they are now, and if values arrive faster than the animation, the dots skip straight to the latest one.
- Reduce Motion: the pattern swaps instantly.

### Ambient light

Only while the popup is open. Closed, the widget runs no timers, and the bar glyph is always static: a fault shows as a shape, not as an animation, so an idle bar costs nothing.

- **Connected LED** breathes in 4 steps of 700 ms (halo alpha 0.10, 0.16, 0.22, 0.16, in `ink`).
- **Healthy numeral** has a very faint radial `ink` glow behind it, at most `a-glow` (0.10). A fault has no glow: red stays on the LED, the chart marks and the banner dot.
- **Connecting.** The dashed ring advances 1/8 turn every 125 ms.
- **Fault LED.** The halo steps out and back over `t-blink` (1 s).

### Reduce Motion

Every animation above, including the dot morph, becomes an instant change of state. Breathing and blinking stop and show their final look (steady halo on a connected LED, dashed ring on a connecting one, halo out on a fault).

### Do not

- No bounce, overshoot or ease-in. No easing at all on dots, and no crossfade of a numeral or icon: morph the dots that differ.
- No looping decoration while the popup is closed, and none in the bar.
- Nothing longer than 300 ms; exits shorter than entrances.
- Do not animate what a keystroke opens many times a day.
- Do not start a scale from 0, and do not animate colour changes of text.

## Copy

- UPPERCASE `label` only for short captions of three words or fewer: axis labels, stat labels, the status word. Everything that reads as a sentence (subtitles, events, banners, helper text) is sentence case, no trailing period on labels and buttons.
- A state label is short ("Not responding"); a banner explains ("The tunnel is up but nothing passes").
- Say what is happening, not a countdown the code does not have: "Reconnecting...", never "in 4 s".
- Faults say what and what to do: "The tunnel looks connected but nothing passes. Reconnecting automatically."

## Accessibility

- Text 4.5:1 or better (`dim` is 6:1). Red text is always paired with a red dot and a word.
- Every graph and numeral has an `aria-label` / `Accessible.name` with the plain value ("Latency 12 milliseconds") and, for a graph, a one-line summary ("steady, 1 restart in the last hour").
- Hit targets in the widget: rows and the switch are at least 36 px; the gear is 36 px in the detail header.

## Implementation notes

- Dots (numeral, LED, bar glyph, chart texture) come from one QML `Canvas` helper; no dot font is shipped. Chart lines use `Shape`/`Canvas` paths with the same theme colours.
- Sampling: ping every refresh (3 s), keep the last 24 h at 1-minute averages in `~/.local/state/omarchy-conduit/` (ring buffer, ~1,440 numbers per VPN).
- A VPN whose probe is `unknown` shows no graph: a dim line "NO ADDRESS TO MEASURE", never an empty matrix.

## What changed from the old Conduit rules

| Old | New |
|---|---|
| Quiet, short labels | Same, plus numbers are dots |
| Theme accent for active | `ink` for active; no accent |
| `urgent` for errors | `signal`, now only for faults |
| 52 px rows, 380 px popup | 60 px rows, 384 px popup (multiples of 6) |
| Gear on every row | Gear lives in the detail header |
| Switch track fills with accent | Switch fills with `ink` |

## Places: folders and file types

The `ConduitDot` icon theme (GTK and Qt, inherits Adwaita for the rest) draws folders and file types on the same 11 × 11 dot grid as the widget icons. A plain folder is the outline; special folders carry a 5 × 5 glyph inside (Documents lines, Download arrow, Music note, Pictures hill, Videos play, Templates frame, Share arrows). Home, Desktop and Trash have their own shapes. File types use the sheet shape with the same glyphs (text, PDF, zip, audio, video, executable). Dots are `ink` (#ececec) with the unlit grid at 14 %.

## App icons

The `Conduit Dot` Omarchy icon set redraws every app icon as a dot icon on a `surface` tile (radius 116 of 512). Apps with a known category get a pictogram (terminal, browser, chat, editor, folder, player, lock); the rest get their first two letters in a 5 × 7 dot font.

## Omarchy theme

The theme ships a palette and a `shell.toml` so the chrome follows this system: filled controls (normal 8 %, hover 14 %, focus 12 % + 1 px ring at 70 %, selected 18 %), a 1 px popup frame at 12 % white, popup padding 18, row gap 10, base font 13. Only `red` (#d71921) is saturated; the other accents are desaturated greys. A theme hook keeps the ConduitDot icon theme, because Omarchy resets icons to Adwaita on each switch.

## Sliders, equalizer and mode pickers (Sony Headphones)

The Sony Headphones widget needs four controls the VPN and Tunnel widgets do not have. This is how each maps to the kit:

| Need in the widget | Component | Notes |
|---|---|---|
| Ambient level 0 to 20 | Slider, unipolar | value shown right, written on release |
| Equalizer band −10 to +10 dB | Slider, bipolar (list) or Equalizer columns | columns when there are 5 to 10 bands and the popup is wide enough |
| Noise control: Off, Noise canceling, Ambient | Segmented | long label widens its cell |
| Equalizer preset | Segmented | moving a band switches to Custom |
| Voice focus, Speak to chat | Switch | as everywhere |
| Battery | Battery | in the popup header, text in the tooltip |

Rules that carry over: values are read as numbers next to the control; dots move in whole steps and never ease; the headset gets one write per gesture; focus is a 2 px `ink` ring; nothing is red unless something is broken.
