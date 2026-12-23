# Popup tests

    tests/ui/run.sh all --shots /tmp/shots
    tests/ui/run.sh docker --plugin-dir ~/Development/omarchy-conduit-docker

Each plugin's popup is opened on a headless sway with its own D-Bus, HOME and runtime directory.
`docker`, `nmcli`, `systemctl` and the headset are stand-ins that log what they were asked, and the
checks read that log or compare the screen before and after a key press. By default the plugins are
read from the repos next to this one, or from the folder in `CONDUIT_REPOS`.

**Needs** an Omarchy machine with `sway`, `wtype`, `grim` and `quickshell`. It does not run in CI.

**Not covered:** how focus behaves on Hyprland (the panel is held at exclusive keyboard focus here),
mouse clicks, vertical bars, and the look of anything (use `--shots` and look).

A new plugin needs `scenarios/<id>.sh` with `setup()` and `scenario()`.
