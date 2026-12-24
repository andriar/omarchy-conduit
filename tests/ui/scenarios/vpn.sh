# shellcheck shell=bash disable=SC2016,SC2154
setup() {
  echo down > "$T/mode"
  printf '#!/bin/bash\necho vpn-list >> %s\ncase $(cat %s/mode) in down) exit 8 ;; one) echo "11111111-1111-1111-1111-111111111111:Office VPN:vpn" ;; esac\necho ---\n' \
    "$CALLS" "$T" > "$T/plugin/scripts/vpn-list.sh"
}
scenario() {
  open; shot unreadable
  changes "first arrow press shows the focus ring" key Down
  n=$(ran vpn-list); key Return; ran_again "Enter presses Try again" vpn-list "$n"
  echo none > "$T/mode"; key Return; shot empty
  changes "Enter on the empty list opens the add view" key Return
  shot add
  echo one > "$T/mode"
}
