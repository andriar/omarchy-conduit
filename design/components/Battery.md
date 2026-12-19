Battery (`ConduitBattery`): the level as a dot numeral plus a gauge of ten dots, one dot per 10 %. Used for a device's battery (headphones, mouse) in a popup header or row.

- **Normal:** `ink` dots, the last lit dot rounds up (84 % shows 9 dots).
- **Charging:** the next unlit dot blinks in two steps of 700 ms; text says "Charging · 62 %". Reduce Motion: it stays dim.
- **Low** (20 % or less, the user can change the limit): the lit dots become rings. The state is told by shape and by the word "Low", not by colour. It is not red: red is reserved for faults (rule 2).
- **Unknown:** a dash numeral, ten dim dots and "No reading".
- In the bar glyph or a tooltip the same information is plain text ("WH-1000XM5 · 84 %"). The gauge has `role="img"` and a label with the percentage.
