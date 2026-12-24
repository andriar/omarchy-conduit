#!/usr/bin/env bash
# Runs inside run.sh's clean environment: starts sway and the plugin, then a scenario.
# A scenario defines setup() (stand-ins and fixtures) and scenario() (steps and checks).
# SC2015: ok and bad always succeed, so "test && ok || bad" runs exactly one of them.
# shellcheck disable=SC1090,SC2015,SC2034
set -uo pipefail
export WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman QT_QUICK_BACKEND=software
CALLS=$T/calls; : > "$CALLS"
pids=()
trap 'kill "${pids[@]}" 2>/dev/null; wait 2>/dev/null' EXIT

# stand-in NAME BODY: a fake command that logs "NAME args" and then runs BODY.
standin() { printf '#!/bin/bash\necho "%s $*" >> %s\n%s\n' "$1" "$CALLS" "${2:-exit 0}" > "$T/bin/$1"; chmod +x "$T/bin/$1"; }
for c in notify-send omarchy-notification-send wl-copy omarchy-launch-tui; do standin "$c"; done
for c in docker nmcli systemctl ssh; do standin "$c" "exit 1"; done
source "$1"
setup

printf 'output HEADLESS-1 resolution 1000x700\n' > "$T/sway.conf"
sway -c "$T/sway.conf" >"$T/sway.log" 2>&1 & pids+=($!)
for _ in $(seq 50); do [[ -S $(find "$XDG_RUNTIME_DIR" -name 'wayland-?' | head -1) ]] && break; sleep 0.2; done
sock=$(find "$XDG_RUNTIME_DIR" -name 'wayland-?' | head -1)
[[ -n $sock ]] || { echo "ui: sway did not start" >&2; cat "$T/sway.log" >&2; exit 2; }
export WAYLAND_DISPLAY=${sock##*/}
# A headless seat has no keyboard; this one stays for the whole run so the panel can take focus.
wtype -s 120000 & pids+=($!)
quickshell -p "$T/cfg" --no-color >"$T/qs.log" 2>&1 & QS=$!; pids+=("$QS")
ipc() { quickshell ipc --pid "$QS" call harness "$@" >/dev/null 2>&1; }
for _ in $(seq 50); do ipc ping && break; sleep 0.2; done
ipc ping || { echo "ui: the plugin did not load" >&2; grep -E "HARNESS|ERROR" "$T/qs.log" >&2; exit 2; }

pass=0 fail=0
ok()  { pass=$((pass+1)); echo "  PASS $1"; }
bad() { fail=$((fail+1)); echo "  FAIL $1"; shot "FAIL-$fail"; }
open()  { ipc open; sleep 1.5; }
key()   { wtype -s 300 -k "$1" -s 100; sleep 0.6; }
type_() { wtype -s 300 "$1" -s 100; sleep 0.6; }
# The whole screen: the bar widget and a popup of up to 552px.
grab() { grim -g "0,0 1000x700" "$1"; }
shot() { [[ -z $SHOTS ]] || grab "$SHOTS/$NAME-$1.png"; }
ran() { grep -c -- "^$1" "$CALLS" || true; }
# ran_again "label" PREFIX COUNT_BEFORE: exactly one more call that starts with PREFIX.
ran_again() { [[ $(ran "$2") -eq $(($3 + 1)) ]] && ok "$1" || bad "$1 (saw $(($(ran "$2") - $3)) new '$2' calls)"; }
called() { grep -q -- "^$2" "$CALLS" && ok "$1" || bad "$1 (no '$2')"; }
not_called() { grep -q -- "^$2" "$CALLS" && bad "$1 (found '$2')" || ok "$1"; }
# changes "label" command...: the screen must differ after the command.
changes() { local label=$1; shift; grab "$T/before.png"; "$@"; grab "$T/after.png"
  cmp -s "$T/before.png" "$T/after.png" && bad "$label (nothing changed on screen)" || ok "$label"; }

echo "$NAME"
scenario
grep -E "(TypeError|ReferenceError)" "$T/qs.log" && bad "no QML errors" || ok "no QML errors"
echo "$NAME: $pass passed, $fail failed"
[[ $fail -eq 0 ]]
