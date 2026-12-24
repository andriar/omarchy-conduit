# shellcheck shell=bash disable=SC2016,SC2154
setup() {
  echo empty > "$T/mode"
  mkdir -p "$T/home/.config/omarchy-conduit-tunnel"
  cat > "$T/tunnels" <<'DATA'
[{"id":"aaaaaaaa","name":"Reports database","target":"user@bastion.example.com","localPort":5432,"remoteHost":"db.internal.example","remotePort":5432},
 {"id":"bbbbbbbb","name":"Staging API","target":"user@bastion.example.com","localPort":8080,"remoteHost":"api.internal.example","remotePort":80},
 {"id":"cccccccc","name":"Cache","target":"user@bastion.example.com","localPort":6379,"remoteHost":"cache.internal.example","remotePort":6379}]
DATA
  printf '#!/bin/bash\nprintf "T\\taaaaaaaa\\tactive\\trunning\\t0\\t%s\\t1\\t\\nT\\tbbbbbbbb\\tfailed\\tfailed\\t3\\t0\\t0\\tPermission denied\\nT\\tcccccccc\\tinactive\\tdead\\t0\\t0\\t0\\t\\nN\\t1\\n"\n' "$(($(date +%s) - 900))" > "$T/plugin/scripts/tunnel-status.sh"
  printf '#!/bin/bash\necho "tunnel-ctl $1 $TID" >> %s\n' "$CALLS" > "$T/plugin/scripts/tunnel-ctl.sh"
  if [[ -n ${WITH_LIST:-1} ]]; then cp "$T/tunnels" "$T/home/.config/omarchy-conduit-tunnel/tunnels.json"; fi
}
scenario() {
  open; shot list
  changes "first arrow press selects a row" key Down
  shot selected
  key Return; sleep 1; called "Enter starts the failed tunnel" "tunnel-ctl start bbbbbbbb"
  key Down; type_ c; called "c copies a running tunnel's address" "wl-copy 127.0.0.1:5432"
  changes "Right opens the settings" key Right
  shot edit
  key Escape; type_ a; shot add
}
