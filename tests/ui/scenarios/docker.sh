# shellcheck shell=bash disable=SC2016,SC2154
setup() {
  echo down > "$T/mode"
  standin docker '[ "$(cat '"$T"'/mode)" = down ] && { echo "Cannot connect to the Docker daemon" >&2; exit 1; }
[ "$1" = ps ] && printf "aaaaaaaaaaaa\trunning\tUp 2 hours (unhealthy)\tapi\t\t0.0.0.0:8080->80/tcp\nbbbbbbbbbbbb\trunning\tUp 2 hours\tweb\tshop\t\ncccccccccccc\trunning\tUp 2 hours\tdb\tshop\t\n"
exit 0'
}
scenario() {
  open; shot unreachable
  changes "first arrow press shows the focus ring" key Down
  n=$(ran "docker ps"); key Return; ran_again "Enter presses Try again" "docker ps" "$n"
  echo up > "$T/mode"; key Return; shot list
  n=$(ran "docker ps"); type_ r; ran_again "r refreshes" "docker ps" "$n"
  key Down; type_ c; called "c copies the published address" "wl-copy 127.0.0.1:8080"
  key Down; key Return; shot confirm
  not_called "stopping a project asks first" "docker compose"
  key Return; sleep 1; called "a second Enter stops the project" "docker compose -p shop stop"
  key Up; type_ o; called "o opens the logs" "omarchy-launch-tui bash -c docker logs"
}
