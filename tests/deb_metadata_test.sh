#!/bin/bash
# Metadatos y contenido de los paquetes .deb construidos de tlania-sounds-es-mx: la voz en español
# (México) de Tania, conjuntos core y extra en cuatro formatos, con los nombres, Provides y
# relaciones de actualización de los paquetes que tlania-asterisk construyó hasta 24.0.0-6.
# Lee solo los paquetes construidos (dpkg-deb -f, -c); no analiza debian/.
#
# Uso: TLANIA_DEB_DIR=<directorio con los archivos .deb> tests/deb_metadata_test.sh
#        (o el directorio como primer argumento). Falla, nunca omite, si no hay paquetes.
set -uo pipefail
dir=${1:-${TLANIA_DEB_DIR:-}}
[ -n "$dir" ] && [ -d "$dir" ] || { echo "FAIL: TLANIA_DEB_DIR is not set or not a directory"; exit 1; }
pass=0; fail=0
ok()  { pass=$((pass+1)); echo "PASS $*"; }
bad() { fail=$((fail+1)); echo "FAIL $*"; }
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
core=tlania-asterisk-sounds-core-es extra=tlania-asterisk-sounds-extra-es

deb_of() { ls "$dir"/"$1"_*_all.deb 2>/dev/null | sort -V | tail -1; }
for p in $core $extra; do
    [ -n "$(deb_of $p)" ] || { echo "FAIL: no ${p}_*_all.deb in $dir"; echo "tests: pass=$pass fail=$((fail+1))"; exit 1; }
done
field() { dpkg-deb -f "$(deb_of "$1")" "$2"; }
paths() { [ -f "$tmp/$1.paths" ] || dpkg-deb -c "$(deb_of "$1")" | awk '{print substr($0, index($0, "./") + 1)}' > "$tmp/$1.paths"; echo "$tmp/$1.paths"; }
version=$(field $core Version)
echo "tlania-sounds-es-mx $version"

# versiones: un solo origen, por encima de la última versión construida por tlania-asterisk (actualización sin epoch)
[ "$(field $extra Version)" = "$version" ] && ok "core-es and extra-es share version $version" || bad "versions differ: $version / $(field $extra Version)"
for p in $core $extra; do
    [ "$(field $p Source | cut -d' ' -f1)" = tlania-sounds-es-mx ] && ok "$p Source tlania-sounds-es-mx" || bad "$p Source: $(field $p Source)"
    dpkg --compare-versions "$version" gt 24.0.0-6 && ok "$p $version > 24.0.0-6 (tlania-asterisk's last build)" || bad "$p $version does not upgrade 24.0.0-6"
    case $version in *:*) bad "$p version has an epoch" ;; *) ok "$p version has no epoch" ;; esac
    [ "$(field $p Architecture)" = all ] && ok "$p Architecture all" || bad "$p Architecture: $(field $p Architecture)"
    grep -qE '(^|, )tlania-asterisk( |,|$)' <<<"$(field $p Depends)" && ok "$p Depends tlania-asterisk" || bad "$p Depends: $(field $p Depends)"
done

# contenido: la voz de Tania, core y extra, cuatro formatos cada uno
for x in gsm ulaw alaw g722; do
    for f in vm-intro hello-world digits/1 vm-login; do
        grep -qxF "/var/lib/asterisk/sounds/es/$f.$x" "$(paths $core)" && ok "core-es ships es/$f.$x" || bad "core-es lacks es/$f.$x"
    done
    for f in 1-yes-2-no ha/alarm; do
        grep -qxF "/var/lib/asterisk/sounds/es/$f.$x" "$(paths $extra)" && ok "extra-es ships es/$f.$x" || bad "extra-es lacks es/$f.$x"
    done
done
# conjuntos completos: 598 mensajes core y 1344 extra en GSM (los tonos y silencios no tienen otro formato)
n=$(grep -c '^/var/lib/asterisk/sounds/es/.*\.gsm$' "$(paths $core)")
[ "$n" = 598 ] && ok "core-es: 598 GSM prompts" || bad "core-es: $n GSM prompts"
n=$(grep -c '^/var/lib/asterisk/sounds/es/.*\.gsm$' "$(paths $extra)")
[ "$n" = 1344 ] && ok "extra-es: 1344 GSM prompts" || bad "extra-es: $n GSM prompts"
grep -qE '\.(wav|sln16)$' <<<"$(cat "$(paths $core)" "$(paths $extra)")" \
    && bad "Spanish sets ship wav or sln16 (left out)" || ok "Spanish sets ship no wav/sln16"
# nada fuera del directorio de sonidos y la documentación (ningún archivo de empaquetado se coló en el contenido)
stray=$(cat "$(paths $core)" "$(paths $extra)" | grep -vE '^/(var(/lib(/asterisk(/sounds(/es(/.*)?)?)?)?)?|usr(/share(/doc(/.*)?)?)?)?/?$')
[ -z "$stray" ] && ok "payload only under /var/lib/asterisk/sounds/es and /usr/share/doc" || bad "stray paths: $(head -3 <<<"$stray" | xargs)"
grep -qE '/sounds/es/(debian|core-|extra-|sources|tests|README)' "$(paths $core)" \
    && bad "core-es ships build tree entries" || ok "core-es ships no build tree entries"
comm -12 <(grep -v '/$' "$(paths $core)" | grep sounds/es/ | sort) <(grep sounds/es/ "$(paths $extra)" | sort) | grep -q . \
    && bad "core-es and extra-es share files" || ok "core-es and extra-es share no file"
dpkg-deb -c "$(deb_of $core)" | awk '$1 ~ /^-/ && $1 != "-rw-r--r--"' | grep -q . \
    && bad "core-es has files not 0644" || ok "core-es files 0644"
for p in $core $extra; do
    grep -qxF "/usr/share/doc/$p/copyright" "$(paths $p)" && ok "$p ships its copyright" || bad "$p lacks copyright"
done

# relaciones: nombres de Debian, el conjunto extra recomendado, el core-es anterior a Tania reemplazado
desc=$(field $core Description; field $extra Description)
[ "$(grep -c 'voice of Tania' <<<"$desc")" -ge 2 ] && ok "descriptions name the voice of Tania" || bad "descriptions: $desc"
provides() { field "$1" Provides | tr -d ' ' | tr ',' '\n'; }
for v in asterisk-core-sounds-es asterisk-core-sounds-es-gsm asterisk-core-sounds-es-g722 asterisk-prompt-es asterisk-prompt-es-mx asterisk-sounds-core-es-gsm; do
    provides $core | grep -qx "$v" && ok "core-es Provides $v" || bad "core-es lacks Provides $v"
done
for v in asterisk-extra-sounds-es asterisk-extra-sounds-es-gsm asterisk-extra-sounds-es-g722; do
    provides $extra | grep -qx "$v" && ok "extra-es Provides $v" || bad "extra-es lacks Provides $v"
done
grep -qE "(^|, )$extra(,|$)" <<<"$(field $core Recommends)" && ok "core-es Recommends extra-es" || bad "core-es Recommends: $(field $core Recommends)"
for f in Breaks Replaces; do
    grep -qF "$core (<< 24.0.0-6~)" <<<"$(field $extra $f)" && ok "extra-es $f the pre-Tania core-es" || bad "extra-es $f: $(field $extra $f)"
done
rels=$(for p in $core $extra; do for f in Depends Recommends Suggests Provides Replaces Breaks Conflicts; do field $p $f; done; done)
if ! grep -qiE "issabel|elastix" <<<"$rels"; then ok "R3: no relation names issabel or elastix"; else bad "R3: no relation names issabel or elastix ($rels)"; fi
for p in $core $extra; do
    dpkg-deb -e "$(deb_of $p)" "$tmp/ctl-$p"
    ls "$tmp/ctl-$p" | grep -qE '^(pre|post)(inst|rm)$' && bad "$p has maintainer scripts" || ok "$p has no maintainer scripts"
done

echo "tests: pass=$pass fail=$fail"
[ "$fail" = 0 ]
