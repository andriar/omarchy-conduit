#!/bin/bash
# shellcheck disable=SC2016
# Offline tests for ./conduit: clone from local repos into a temp dir, no omarchy needed.
set -uo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
pass=0; fail=0
ok() { pass=$((pass+1)); }
bad() { fail=$((fail+1)); echo "FAIL: $*"; }
check() { if eval "$2"; then ok; else bad "$1"; fi; }

# Fake upstream repos, laid out as the registry expects them.
mkdir -p "$tmp/up"
for r in omarchy-conduit-vpn omarchy-conduit-tunnel omarchy-conduit-sony-headphones omarchy-conduit-docker; do
  mkdir "$tmp/up/$r"; (cd "$tmp/up/$r" && git init -q -b main && echo '{"version":"1.0.0"}' >manifest.json && git add -A \
    && git -c user.name=t -c user.email=t@t commit -q -m init)
done
mkdir "$tmp/up/omarchy-conduit-dot-theme"
(cd "$tmp/up/omarchy-conduit-dot-theme" && git init -q -b main && printf '#!/bin/bash\ntouch "%s/theme-installed-$NO_APPLY"\n' "$tmp" >install.sh \
  && git add -A && git -c user.name=t -c user.email=t@t commit -q -m init)

export CONDUIT_BASE="$tmp/up" CONDUIT_PLUGINS_DIR="$tmp/plugins" CONDUIT_STATE_DIR="$tmp/state" CONDUIT_NO_OMARCHY=1
c="$here/conduit"

check "list shows 5 repos" '[[ $("$c" list | wc -l) -eq 6 ]]'
check "dry-run installs nothing" '"$c" --dry-run install >/dev/null && [[ ! -e $tmp/plugins ]]'
check "unknown id fails" '! "$c" install nope 2>/dev/null'
"$c" install >/dev/null 2>&1
check "plugin vpn cloned" '[[ -d $tmp/plugins/io.github.andriar.conduit-vpn/.git ]]'
check "plugin tunnel cloned" '[[ -d $tmp/plugins/io.github.andriar.conduit-tunnel/.git ]]'
check "plugin sony cloned" '[[ -d $tmp/plugins/io.github.andriar.conduit-sony-headphones/.git ]]'
check "plugin docker cloned" '[[ -d $tmp/plugins/io.github.andriar.conduit-docker/.git ]]'
check "theme cloned and installed without applying" '[[ -f $tmp/theme-installed-1 ]]'
check "status reports installed" 'grep -Eq "vpn +installed +1.0.0" <<<"$("$c" status)"'
check "install is idempotent" '"$c" install vpn >/dev/null 2>&1'
(cd "$tmp/up/omarchy-conduit-vpn" && echo '{"version":"1.1.0"}' >manifest.json && git -c user.name=t -c user.email=t@t commit -q -am bump)
check "status sees an update" 'grep -Eq "vpn +behind 1" <<<"$("$c" status)"'
"$c" update vpn >/dev/null 2>&1
check "update pulls the new version" '[[ $(jq -r .version "$tmp/plugins/io.github.andriar.conduit-vpn/manifest.json") == 1.1.0 ]]'
"$c" uninstall vpn >/dev/null 2>&1
check "uninstall removes the plugin" '[[ ! -d $tmp/plugins/io.github.andriar.conduit-vpn ]]'
check "doctor ok" '[[ $("$c" doctor) == ok ]]'

# look: opt-in Hyprland look. Declined by default, exact restore on off.
hy="$tmp/hypr"; mkdir -p "$hy"; printf -- '-- mine\nhl.config({})' >"$hy/looknfeel.lua"
# shellcheck disable=SC2034  # sum is read inside the quoted check strings
sum=$(sha256sum "$hy/looknfeel.lua")
export CONDUIT_HYPR_DIR="$hy" CONDUIT_NO_OMARCHY=1
check "look asks first and a no changes nothing" '! echo n | "$c" look on >/dev/null 2>&1 && [[ $(sha256sum "$hy/looknfeel.lua") == "$sum" ]]'
"$c" --yes look on >/dev/null 2>&1
check "look on copies the file and adds one line" '[[ -f $hy/conduit-look.lua && $(grep -c "conduit:look" "$hy/looknfeel.lua") == 1 ]]'
"$c" --yes look on >/dev/null 2>&1
check "look on twice adds no second line" '[[ $(grep -c "conduit:look" "$hy/looknfeel.lua") == 1 ]]'
"$c" look off >/dev/null 2>&1
check "look off restores looknfeel.lua exactly" '[[ ! -f $hy/conduit-look.lua && $(sha256sum "$hy/looknfeel.lua") == "$sum" ]]'

echo "conduit tests: $pass passed, $fail failed"; [[ $fail -eq 0 ]]
