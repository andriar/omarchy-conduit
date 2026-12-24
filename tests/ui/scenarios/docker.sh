# shellcheck shell=bash disable=SC2016,SC2154
setup() {
  echo down > "$T/mode"
  cat > "$T/ps.txt" <<'DATA'
aaaaaaaaaaaa	running	Up 2 hours (unhealthy)	api	shop	0.0.0.0:8080->80/tcp
dddddddddddd	exited	Exited (1) 4 minutes ago	worker	shop	
bbbbbbbbbbbb	running	Up 2 hours	web	shop	0.0.0.0:3000->3000/tcp
cccccccccccc	running	Up 2 hours	db	shop	0.0.0.0:5432->5432/tcp
eeeeeeeeeeee	running	Up 3 days	grafana	monitoring	
ffffffffffff	running	Up 3 days	prometheus	monitoring	
111111111111	exited	Exited (0) 2 days ago	cache	old	
222222222222	exited	Exited (137) 5 days ago	scratch		
DATA
  standin docker '[ "$(cat '"$T"'/mode)" = down ] && { echo "Cannot connect to the Docker daemon" >&2; exit 1; }
[ "$1" = ps ] && cat '"$T"'/ps.txt
exit 0'
}
scenario() {
  open; shot unreachable
  changes "first arrow press shows the focus ring" key Down
  n=$(ran "docker ps"); key Return; ran_again "Enter presses Try again" "docker ps" "$n"
  echo up > "$T/mode"; key Return; shot list
  n=$(ran "docker ps"); type_ r; ran_again "r refreshes" "docker ps" "$n"
  key Down; shot selected; type_ c; called "c copies the published address" "wl-copy 127.0.0.1:8080"
  # worker, monitoring, grafana, prometheus, shop
  for _ in 1 2 3 4 5; do key Down; done
  key Return; shot confirm
  not_called "stopping a project asks first" "docker compose"
  key Return; sleep 1; called "a second Enter stops the project" "docker compose -p shop stop"
  key Up; type_ o; called "o opens the logs" "omarchy-launch-tui bash -c docker logs"
  open; for _ in $(seq 12); do key Down; done; key Return; shot stopped
}
