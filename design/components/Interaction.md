Live reference for the interaction and motion rules: hover, press and keyboard focus on every control, plus the ambient light of the status LED. Hover, press, Tab to it, and click the switch and the range control.

- Buttons: primary fills 88 % then 76 % `ink` with scale 0.97 on press; secondary and icon buttons use an `ink` overlay of 6 % then 12 %. Timing 90 ms hover, 80 ms press, 120 ms release.
- Row: `surface` at 60 % on hover, 100 % and scale 0.985 on press. Keyboard focus is a 2 px `ink` outline with a 2 px offset, shown instantly.
- Switch: the knob scales 1.1 on hover, stretches 12 to 16 px on press and slides in 140 ms; the track fill fades in 120 ms.
- Ambient: the connected LED breathes in 4 steps of 700 ms, the connecting ring advances 1/8 turn per 125 ms, the fault halo steps over 1 s. All stepped with `steps()`, none eased.
- With Reduce Motion on, all of it is static.
- Dot morph: click the numeral (0-9) or the icon (play, pause, stop, refresh). Only the dots that differ flip, each in 2 steps of 60 ms, columns staggered left to right (40 ms numeral, 16 ms icon, 280 ms at most). "Fast values" shows that new values restart from the current dots and never queue.
