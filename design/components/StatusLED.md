State of one VPN as a single 12 px dot.

| State | Shape | Motion |
|---|---|---|
| Connected | lit `ink` dot | none |
| Off | `dim` ring | none |
| Connecting | dashed ring | blinks in 2 steps over `blink` (1 s) |
| Fault | `signal` dot with a halo ring | halo steps out and back every 1 s |

Shape carries the meaning, colour only reinforces it. Under Reduce Motion the connecting ring is static and the fault halo does not animate.
