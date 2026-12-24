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
  # Down the popup by keyboard: mode, level, voice, preset, equalizer.
  changes "Down puts the cursor on noise control" key Down
  shot cursor-mode
  key Down; key Right; sleep 1; called "Right raises the ambient level" "sony --json anc --level 11"
  shot cursor-level
  key Down; key Return; sleep 1; called "Enter switches focus on voice" "sony --json anc --voice on"
  shot cursor-voice
  key Down; key Return; shot preset-open
  key Down; key Return; sleep 1; called "a preset is picked from the open list" "sony preset "
  key Down; key Right; key Return; changes "a held band moves with Up" key Up
  sleep 1; called "the held band is written" "sony set 400="
  shot cursor-eq
  changes "Escape lets go of the band" key Escape
  shot cursor-released
  n=$(ran "sony set "); key Up; key Up; key Up; key Up; key Left; sleep 1
  called "Up leaves the equalizer and Left changes the mode above" "sony --json anc "
  if [[ $(ran "sony set ") -eq $n ]]; then ok "no band is written after letting go"; else bad "no band is written after letting go"; fi
  shot cursor-end
  key Escape; echo nc > "$T/state/mode"
  changes "reopening reads the headset again" open
  shot nc
}
