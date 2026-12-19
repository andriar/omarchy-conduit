One VPN, 60 px high, 12 px radius, on a 336 px list. From the left: StatusLED, name + subtitle (sentence case, `dim`, 12 px), Spark with its number, switch.

- Active row sits on `surface` (`#151515`, visible on OLED black) with a bold name. No left bar, no accent tint.
- Subtitle for a connected VPN is its address; uptime lives in the detail view. Otherwise `kind · state`. A fault says `Not responding`; a rejected login says `Login rejected · check password`.
- Tapping the row opens the detail view; only the switch toggles. The gear is not on the row.
- Keyboard focus is a 2 px `ink` outline, 2 px offset.
