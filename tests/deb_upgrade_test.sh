#!/bin/bash
# Upgrade from the Spanish sound packages that tlania-asterisk built (24.0.0-6) to the ones of
# this source package (FX-29), on a booted Debian 13 system (systemd as PID 1, root, apt able
# to reach a Debian mirror).
#
#   TLANIA_OLD_DEB_DIR=<tlania-asterisk 24.0.0-6 .debs, with its -sounds-core-es/-extra-es>
#   TLANIA_DEB_DIR=<this build>
#   [TLANIA_ASTERISK_DEB_DIR=<tlania-asterisk >= 24.0.0-7 .debs, upgraded in the same step>]
#   tests/deb_upgrade_test.sh
#
# Destructive for the system it runs on: run it only in a throwaway container or VM, e.g. one
# started from tlania/base:deb13. Asserts:
# - the old set installs; one apt-get install of the new packages upgrades it without a
#   file clash ("trying to overwrite") and leaves dpkg consistent;
# - the sound packages now come from tlania-sounds-es-mx at the new version, own the same
#   prompt paths as before, and Asterisk (default language es) indexes every prompt in GSM,
#   u-law, a-law and G.722;
# - removing extra-es and purging core-es removes their prompts and keeps tlania-asterisk.
set -uo pipefail
old=${TLANIA_OLD_DEB_DIR:-} new=${TLANIA_DEB_DIR:-${1:-}} ast=${TLANIA_ASTERISK_DEB_DIR:-}
[ -n "$old" ] && [ -d "$old" ] || { echo "FAIL: TLANIA_OLD_DEB_DIR is not set or not a directory"; exit 1; }
[ -n "$new" ] && [ -d "$new" ] || { echo "FAIL: TLANIA_DEB_DIR is not set or not a directory"; exit 1; }
[ "$(id -u)" = 0 ] || { echo "FAIL: must run as root"; exit 1; }
[ -d /run/systemd/system ] || { echo "FAIL: systemd is not PID 1 here"; exit 1; }
pass=0; fail=0
ok()  { pass=$((pass+1)); echo "PASS $*"; }
bad() { fail=$((fail+1)); echo "FAIL $*"; }
export DEBIAN_FRONTEND=noninteractive
deb() { ls "$1"/"$2"_*_"$3".deb 2>/dev/null | sort -V | tail -1; }
core=tlania-asterisk-sounds-core-es extra=tlania-asterisk-sounds-extra-es
log=$(mktemp -d); trap 'rm -rf "$log"' EXIT
ver() { dpkg-query -W -f='${Version}' "$1" 2>/dev/null; }
src() { dpkg-query -W -f='${source:Package}' "$1" 2>/dev/null; }

# 1. the set tlania-asterisk 24.0.0-6 installed
oldset="$(deb "$old" tlania-asterisk amd64) $(deb "$old" tlania-asterisk-odbc amd64) $(deb "$old" $core all) $(deb "$old" $extra all)"
[ "$(wc -w <<<"$oldset")" = 4 ] || { echo "FAIL: TLANIA_OLD_DEB_DIR lacks tlania-asterisk, -odbc, $core or $extra"; exit 1; }
apt-get update -qq >/dev/null 2>&1
if apt-get install -y -q $oldset > "$log/old.log" 2>&1; then
    ok "old set installed (tlania-asterisk $(ver tlania-asterisk), $core $(ver $core))"
else
    bad "install of the old set"; tail -20 "$log/old.log"; echo "tests: pass=$pass fail=$fail"; exit 1
fi
oldv=$(ver $core)
[ "$(src $core)" = tlania-asterisk ] && ok "old $core comes from tlania-asterisk $oldv" || bad "old $core source: $(src $core)"
# the prompt paths (the docs differ: the old packages carried Asterisk's ChangeLog)
prompts() { dpkg -L "$1" | grep '^/var/lib/asterisk/sounds/es/' | sort; }
for p in $core $extra; do prompts $p > "$log/$p.before"; done

# 2. the upgrade: the new sound packages (and tlania-asterisk >= 24.0.0-7 when given) in one step
newset="$(deb "$new" $core all) $(deb "$new" $extra all)"
[ "$(wc -w <<<"$newset")" = 2 ] || { echo "FAIL: TLANIA_DEB_DIR lacks $core or $extra"; exit 1; }
if [ -n "$ast" ]; then
    newset="$newset $(deb "$ast" tlania-asterisk amd64) $(deb "$ast" tlania-asterisk-odbc amd64)"
fi
if apt-get install -y -q $newset > "$log/up.log" 2>&1; then
    ok "apt-get install of the new packages upgrades the old set"
else
    bad "upgrade failed"; tail -20 "$log/up.log"
fi
grep -q 'trying to overwrite' "$log/up.log" && bad "file clash: $(grep 'trying to overwrite' "$log/up.log" | head -2)" \
    || ok "no file clash during the upgrade"
[ -z "$(dpkg --audit 2>&1)" ] && ok "dpkg --audit clean" || bad "dpkg --audit: $(dpkg --audit 2>&1 | head -3)"
newv=$(dpkg-deb -f "$(deb "$new" $core all)" Version)
for p in $core $extra; do
    [ "$(ver $p)" = "$newv" ] && ok "$p upgraded $oldv -> $newv" || bad "$p version $(ver $p), expected $newv"
    [ "$(src $p)" = tlania-sounds-es-mx ] && ok "$p now from tlania-sounds-es-mx" || bad "$p source: $(src $p)"
    prompts $p > "$log/$p.after"
    diff -q "$log/$p.before" "$log/$p.after" >/dev/null && ok "$p owns the same $(wc -l < "$log/$p.after") prompt paths as before" \
        || bad "$p file list changed: $(diff "$log/$p.before" "$log/$p.after" | head -4 | xargs)"
done
if [ -n "$ast" ]; then
    av=$(dpkg-deb -f "$(deb "$ast" tlania-asterisk amd64)" Version)
    [ "$(ver tlania-asterisk)" = "$av" ] && ok "tlania-asterisk upgraded to $av" || bad "tlania-asterisk $(ver tlania-asterisk), expected $av"
fi
missing=0
while read -r f; do [ -d "$f" ] || [ -e "$f" ] || missing=$((missing+1)); done < <(cat "$log/$core.after" "$log/$extra.after")
[ "$missing" = 0 ] && ok "every listed prompt exists on disk" || bad "$missing listed paths missing on disk"

# 3. Asterisk uses them: default language es, each prompt in the four formats
systemctl restart asterisk
for _ in $(seq 30); do asterisk -rx 'core show version' >/dev/null 2>&1 && break; sleep 1; done
asterisk -rx 'core show settings' 2>/dev/null | grep -qE 'Default language:[[:space:]]+es$' \
    && ok "core show settings: default language es" || bad "default language: $(asterisk -rx 'core show settings' 2>/dev/null | grep -i 'default language')"
for snd in vm-intro hello-world 1-yes-2-no; do
    # "Language es:" followed by one "Format: <ext>" line per format, until the next language
    fmts=$(asterisk -rx "core show sound $snd" 2>/dev/null |
        awk '/^[[:space:]]*Language /{es = ($2 == "es:")} es && $1 == "Format:" {print $2}' | sort | xargs)
    [ "$fmts" = "alaw g722 gsm ulaw" ] && ok "core show sound $snd: es in $fmts" || bad "core show sound $snd: es formats '$fmts'"
done

# 4. remove and purge
apt-get remove -y -q $extra > "$log/rm.log" 2>&1 && ok "remove $extra" || bad "remove $extra"
[ -e /var/lib/asterisk/sounds/es/1-yes-2-no.gsm ] && bad "extra prompts left after remove" || ok "extra prompts gone after remove"
apt-get purge -y -q $core > "$log/purge.log" 2>&1 && ok "purge $core" || bad "purge $core"
left=$(find /var/lib/asterisk/sounds/es -type f 2>/dev/null | wc -l)
[ "$left" = 0 ] && ok "no Spanish prompt left after purge" || bad "$left files left in /var/lib/asterisk/sounds/es"
dpkg-query -W -f='${Status}' tlania-asterisk 2>/dev/null | grep -q 'install ok installed' \
    && ok "tlania-asterisk stays installed" || bad "tlania-asterisk removed with the sounds"

echo "tests: pass=$pass fail=$fail"
[ "$fail" = 0 ]
