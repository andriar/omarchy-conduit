#!/bin/bash
# shellcheck disable=SC2016
# hygiene.sh must catch each kind of leak and stay quiet on clean files.
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
h="$here/scripts/hygiene.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
# Fixtures are assembled at run time (P is empty) so this file holds no literal secret and
# no scanner mistakes the test data for a leak.
P=""

# case <name> <expect: pass|fail> <file> <content> [denylist]
case_() {
  local name=$1 want=$2 file=$3 content=$4 deny=${5:-}
  local d="$tmp/$pass-$fail-$RANDOM"; mkdir -p "$d"; (cd "$d" && git init -q && mkdir -p "$(dirname "$file")" && printf '%s\n' "$content" >"$file" && git add -A)
  local rc; (cd "$d" && HYGIENE_DENYLIST="$deny" bash "$h" >/dev/null 2>&1); rc=$?
  if { [[ $want == pass && $rc -eq 0 ]] || [[ $want == fail && $rc -ne 0 ]]; }; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $name (wanted $want, rc=$rc)"; fi
}

case_ "clean file"                    pass README.md "Hello world, see https://example.com/docs"
case_ "noreply email allowed"         pass README.md "Co-Authored-By: A <3871359+andriar@users.noreply.github.com>"
case_ "example email allowed"         pass README.md "mail user@example.com"
case_ "private key"                   fail key.txt  "-----BEGIN OPENSSH PRIV""ATE KEY-----"
case_ "aws key id"                    fail a.txt    "id=AK${P}IAABCDEFGHIJKLMNOP"
case_ "github token"                  fail a.txt    "token gh${P}p_abcdefghijklmnopqrstuvwxyz0123456789"
case_ "slack token"                   fail a.txt    "xo${P}xb-1234567890-abcdefghij"
case_ "jwt"                           fail a.txt    "ey${P}JhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjM0NTY3ODkwIn0.abcdefghijkl"
case_ "credentials in a url"          fail a.txt    "postgres:/${P}/admin:hunter2pw@${P}db.internal.example.net/app"
case_ "personal email"                fail a.txt    "contact: someone@${P}gmail.com"
case_ "work email"                    fail a.txt    "ping dev@${P}somecompany.io"
case_ "deny-list hit"                 fail a.txt    "built at AcmeSecretCorp" "acmesecretcorp"
case_ "deny-list is case-insensitive" fail a.txt    "ACMESECRETCORP" "acmesecretcorp"
case_ "deny-list empty is skipped"    pass a.txt    "AcmeSecretCorp" ""
case_ "image outside docs"            fail src/shot.png "x"
case_ "root preview.png is allowed"    pass preview.png "x"
case_ "image in docs"                 pass docs/shot.png "x"
case_ "env file"                      fail .env     "A=1"
case_ "ovpn profile"                  fail work.ovpn "client"
case_ "ssh-style git remote ok"       pass README.md "git clone git@github.com:andriar/x.git"

echo "hygiene tests: $pass passed, $fail failed"; [[ $fail -eq 0 ]]
