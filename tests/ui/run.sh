#!/usr/bin/env bash
# Popup tests for the Conduit plugins on a private headless display.
#   tests/ui/run.sh <vpn|tunnel|sony|docker|all> [--plugin-dir DIR] [--shots DIR]
# Nothing touches your desktop: its own sway, D-Bus, HOME and runtime dir, and stand-ins for
# docker, nmcli, systemctl and the headset. Needs Omarchy, sway, wtype, grim and quickshell.
set -euo pipefail
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
die() { echo "ui: $*" >&2; exit 2; }

what=${1:-}; [[ -n $what ]] || die "say which plugin: vpn, tunnel, sony, docker or all"; shift
dir="" shots=""
while (($#)); do
  case $1 in
    --plugin-dir) dir=${2:?}; shift 2 ;;
    --shots) shots=${2:?}; shift 2 ;;
    *) die "unknown option $1" ;;
  esac
done
for t in sway swaymsg wtype grim quickshell dbus-run-session jq python3; do command -v "$t" >/dev/null || die "missing: $t"; done
omarchy=${OMARCHY_PATH:-/usr/share/omarchy}
[[ -d $omarchy/shell/Ui ]] || die "no Omarchy shell at $omarchy"

if [[ $what == all ]]; then
  [[ -z $dir ]] || die "--plugin-dir works with one plugin"
  rc=0; for p in vpn tunnel sony docker; do "${BASH_SOURCE[0]}" "$p" ${shots:+--shots "$shots"} || rc=1; done; exit $rc
fi
[[ -f $here/scenarios/$what.sh ]] || die "no scenario for '$what'"
repo="omarchy-conduit-$what"; [[ $what == sony ]] && repo="omarchy-conduit-sony-headphones"
[[ -n $dir ]] || dir=${CONDUIT_REPOS:-$here/../../..}/$repo
[[ -f $dir/manifest.json ]] || die "no plugin at $dir (use --plugin-dir)"

# Short path: a Wayland socket path must fit in 108 bytes.
T=$(mktemp -d /tmp/conduit-ui.XXXXXX); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/cfg" "$T/plugin" "$T/rt" "$T/home/.config" "$T/home/.local/state/omarchy/current"; chmod 700 "$T/rt"
cp -r "$dir/." "$T/plugin/"; rm -rf "$T/plugin/.git"
theme=$HOME/.local/state/omarchy/current/theme
[[ -e $theme ]] && cp -rL "$theme" "$T/home/.local/state/omarchy/current/theme"
for i in "$omarchy"/shell/*; do [[ ${i##*/} == shell.qml || ${i##*/} == Ui ]] || ln -s "$i" "$T/cfg/${i##*/}"; done
cp -r "$omarchy/shell/Ui" "$T/cfg/Ui"
# sway drops keyboard focus when a layer surface goes from Exclusive to OnDemand; Hyprland does not.
# So in this copy the panel keeps Exclusive. How focus behaves on Hyprland is therefore not tested here.
sed -i 's/(focusPrimed ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.Exclusive)/WlrKeyboardFocus.Exclusive/' "$T/cfg/Ui/KeyboardPanel.qml"
# No background polling, so every logged command comes from a key press.
sed -i -E 's/interval: .*refreshSec[^/]*1000.*$/interval: 3600000/' "$T/plugin/Panel.qml"
grep -q 'interval: 3600000' "$T/plugin/Panel.qml" || die "could not switch off polling in $dir/Panel.qml"
sed "s|@PLUGIN@|$T/plugin|" "$here/shell.qml" > "$T/cfg/shell.qml"
[[ -z $shots ]] || { mkdir -p "$shots"; shots=$(cd "$shots" && pwd); }

# env -i goes outside dbus-run-session: services the private bus starts inherit that environment,
# and with the real one they attach to (and break) the desktop portals.
env -i HOME="$T/home" XDG_RUNTIME_DIR="$T/rt" PATH="$T/bin:/usr/bin" LANG=C.UTF-8 \
  OMARCHY_PATH="$omarchy" T="$T" SHOTS="$shots" NAME="$what" \
  timeout 120 dbus-run-session bash "$here/session.sh" "$here/scenarios/$what.sh" 2>"$T/bus.log"
