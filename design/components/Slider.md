Slider (`ConduitSlider`): a value on a line of dots. One dot per step; the lit dots show the value, a round thumb sits on the current dot.

- **Unipolar** (0 to 20, e.g. ambient level): dots from the minimum up to the value are lit.
- **Bipolar** (−10 to +10, e.g. an equalizer band): the zero dot is larger and stays visible; the lit dots run from zero to the value, left for negative, right for positive.
- **Steps, never in between.** The thumb jumps from dot to dot, no easing, as dots do everywhere in Conduit Dot. Keep at most 21 steps; with more, show a plain track.
- **The value is written next to it** in `ink`, bold when it is not the neutral value, `dim` when it is (0 on a bipolar slider). Bipolar values use a real minus sign.
- **One write per drag.** While dragging the widget shows the live value; the change is sent once, on release (`committed`), or on each key press.
- **Sizes.** Dot pitch follows the width (about 12 px at 250 px). Lit dot radius 3.5, unlit 2 at 22 % opacity, thumb 16 px (hover 18, pressed 20). Hit area 28 px high.
- **Keyboard.** Arrows ±1 step, PageUp and PageDown ±5, Home and End to the ends. Focus is a 2 px `ink` ring, 2 px offset, around the thumb. Role `slider` with `aria-valuenow`, `-min`, `-max`.
- **Disabled** is 45 % opacity and not focusable.
