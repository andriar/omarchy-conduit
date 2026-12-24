# shellcheck shell=bash disable=SC2016,SC2154
setup() {
  echo disconnected > "$T/mode"
  mkdir -p "$T/state"; echo ambient > "$T/state/mode"; echo excited > "$T/state/preset"
  printf '%s\n' "clear-bass=3" "400=1" "1k=0" "2.5k=-2" "6.3k=4" "16k=6" > "$T/state/bands"
  cp "$T/plugin/tests/fake-sonyeq.sh" "$T/fake"
  printf '#!/bin/bash\necho "sony $*" >> %s\nFAKE_SONYEQ_STATE=%s FAKE_SONYEQ_MODE=$(cat %s) exec bash %s "$@"\n' "$CALLS" "$T/state" "$T/mode" "$T/fake" \
    > "$T/plugin/scripts/sony.sh"
}
scenario() {
  open; shot disconnected
  changes "first arrow press shows the focus ring" key Down
  n=$(ran "sony "); key Return; ran_again "Enter presses Try again" "sony " "$n"
  echo ok > "$T/mode"; key Return; sleep 1; shot ambient
  key Escape; echo nc > "$T/state/mode"
  changes "reopening reads the headset again" open
  shot nc
}
