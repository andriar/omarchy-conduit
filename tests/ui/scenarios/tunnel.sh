# shellcheck shell=bash disable=SC2154
setup() { :; }
scenario() {
  open; shot empty
  changes "first arrow press shows the focus ring" key Down
  changes "Enter on the empty list opens the add form" key Return
  shot add
}
