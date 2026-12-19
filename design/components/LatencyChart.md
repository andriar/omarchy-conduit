The detail view's chart. A real line chart, because the person has to read it: a 1.75 px `ink` line gives the exact value, and dots only add texture and meaning.

- Size 336 × 96 px: a 40 px gutter for the y labels (`36 MS`, `18`, `0`) and a 288 px plot. One point per 32 s at 1 h; 8 s at 15 min; 13 min at 24 h. Time labels (start, middle, now) sit under it.
- **Line**: `ink`, round joins, no smoothing (a smoothed line hides spikes). **End dot**: the latest sample with a soft halo.
- **Under the line**: a dot field at the dot pitch, `ink` at 30 % (texture, not data).
- **Grid**: dotted rules at the top, middle and baseline. Scale is `0 to 1.5 × p95`, rounded up to 10 ms.
- **Lost samples**: the line breaks and the gap is a `signal` dot field, at least 14 px wide so one lost sample is still visible.
- **Restart**: a dotted `signal` vertical rule with one `signal` dot at the top.
- **Hover / keyboard focus**: hairline crosshair, a ringed dot on the line and a card (`surface`, `hairline`) with time and value, placed below the marker dots so it never hides them.
- **First minute**: no line; the grid and "COLLECTING DATA..." between the rules.
- Accessible summary: "Latency, last hour: steady, 1 restart".
