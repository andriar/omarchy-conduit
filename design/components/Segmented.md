Segmented control (`ConduitSegmented`): pick one of 2 to 4 options. It generalizes the range control of the VPN detail view and is also the mode picker (Off, Noise canceling, Ambient) and the equalizer preset picker.

- A pill-shaped track (`ink` 6 %) holds the options; the selected option sits on a pill of `ink` 20 %. No outlines.
- The pill slides to the new option in 140 ms with the standard ease-out. Reduce Motion: it jumps.
- Labels are small caps, 11 px, `dim`; the selected one and the hovered one are `ink`. Cell height 30 px, 16 px side padding, so a long label ("Noise canceling") widens its own cell.
- Left and Right move and select (roving focus); only the selected option is in the tab order. Role `radiogroup` with `radio` options.
- Do not use it for more than 4 options (use a dropdown) or for on/off (use the switch).
