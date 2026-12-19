Equalizer columns (`ConduitEqColumns`): the whole equalizer as one dot matrix. One column per band, 21 rows for −10 to +10 dB, drawn from the zero row outward. The shape of the curve reads at a glance, which a stack of sliders does not do.

- **Use it for 5 to 10 bands.** With more bands, or on a narrow popup, use a list of horizontal sliders (`Slider`, bipolar) with the band name on the left and the value on the right.
- **Per column:** drag up and down, or focus it and use ↑ ↓ (PageUp and PageDown ±5). Column pitch 52 px, row pitch 10 px, lit dot radius 3.6, zero row 2.6, unlit 1.7 at 30 %.
- **Value and frequency under each column.** The value is bold, `dim` at 0. Frequency labels are small caps in `dim`.
- **Preset control above** (a `Segmented`). Moving a band switches it to Custom, as the headset's phone app does. Choosing a preset moves the columns one after another, 40 ms apart, each flipping in whole ticks (the dot morph rule).
- **One write per drag.** The widget sends the band values when the pointer is released, not while it moves.
- **Reduce Motion:** a preset change swaps all columns at once.
