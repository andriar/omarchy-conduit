# Conduit

The Conduit family for the Omarchy desktop: bar widgets and a theme that share one design language, **Conduit Dot** (dot-matrix, black, white and one red, filled surfaces instead of outlines).

This repo holds two things:

1. **Plugin rules and docs.** How to build a Conduit plugin, in `docs/`. The design system itself (foundation, rules, tokens, component specs and previews) is in its own repo: [conduit-design-system](https://github.com/andriar/conduit-design-system).
2. **The mapper.** `./conduit` installs and updates the other Conduit repos.

| Repo | What it is |
|---|---|
| [omarchy-conduit-vpn](https://github.com/andriar/omarchy-conduit-vpn) | VPN bar widget with latency chart, history and auto-reconnect |
| [omarchy-conduit-tunnel](https://github.com/andriar/omarchy-conduit-tunnel) | SSH tunnel bar widget |
| [omarchy-conduit-sony-headphones](https://github.com/andriar/omarchy-conduit-sony-headphones) | Sony headphones bar widget: battery, noise control, equalizer (needs `sonyeq`) |
| [omarchy-conduit-docker](https://github.com/andriar/omarchy-conduit-docker) | Docker bar widget: containers by Compose project, start and stop |
| omarchy-conduit-dot-theme | Omarchy theme, app icon set, folder icon theme, wallpapers |

## Quick start

    git clone https://github.com/andriar/omarchy-conduit.git
    cd omarchy-conduit
    ./conduit doctor          # needs git and jq (and omarchy)
    ./conduit install         # VPN, Tunnel, Sony Headphones, Docker and the theme
    ./conduit status          # installed, behind, missing
    ./conduit update          # pull everything, re-install the theme

Install one thing: `./conduit install vpn`. Preview without changing anything: `./conduit --dry-run install`. Remove: `./conduit uninstall tunnel`.

Plugins are cloned into `~/.config/omarchy/plugins/` and put on the right side of the bar. The theme is cloned into `~/.local/share/omarchy-conduit/repos/theme` and installed from there; it also switches Omarchy to "Conduit Dot". Switch back with `omarchy theme set "<other theme>"`.

## The design system

The design system is its own repository: [andriar/conduit-design-system](https://github.com/andriar/conduit-design-system). Read in this order:

1. [`FOUNDATION.md`](https://github.com/andriar/conduit-design-system/blob/main/FOUNDATION.md): principles, colour roles, dots and charts, components, views, motion, accessibility, copy.
2. [`tokens.json`](https://github.com/andriar/conduit-design-system/blob/main/tokens.json): colour, spacing, radius, timing and state tokens.
3. [`components/`](https://github.com/andriar/conduit-design-system/tree/main/components): one short spec and one browser preview per component.
4. [`docs/PLUGIN-RULES.md`](docs/PLUGIN-RULES.md): how to build a Conduit plugin (security rules, the shared UI kit and its pinned `ui.lock`).
5. [`docs/USING.md`](docs/USING.md): using the theme, adding a new Conduit repo, keeping the kit in sync.

The six rules in one breath: the dot is the signature; precision where a value is read; black, white and one red; state is never colour alone; surfaces, not outlines (one solid element per view); motion changes things in whole dot ticks and respects Reduce Motion.

## Develop

    bash tests/conduit.test.sh    # offline: clones from temporary local repos
    shellcheck conduit
    tests/ui/run.sh all           # popup tests on a private headless display, see tests/ui/README.md

Add a repo to the family by adding an entry to `repos.json` (`id`, `repo`, `kind` = `plugin` or `theme`, and `plugin` for plugins). A `theme` repo must have an `install.sh` at its root that honours `NO_APPLY=1`.
