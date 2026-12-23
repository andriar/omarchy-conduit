# shellcheck shell=bash disable=SC2154
setup() {
  printf '#!/bin/bash\necho "sony $*" >> %s\necho %s\n' "$CALLS" "'{\"error\":\"no headset is connected\",\"disconnected\":true}'" \
    > "$T/plugin/scripts/sony.sh"
}
scenario() {
  open; shot disconnected
  changes "first arrow press shows the focus ring" key Down
  n=$(ran "sony "); key Return; ran_again "Enter presses Try again" "sony " "$n"
}
