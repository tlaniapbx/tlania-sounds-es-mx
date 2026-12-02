#!/bin/sh
# Prepara el árbol de código fuente de Debian de tlania-sounds-es-mx (formato 3.0 (quilt)):
# los ocho tarballs de voz nombrados en sources/tlania-sounds-es-mx.sha256 se convierten en los tarballs
# orig, byte por byte, después de verificar su SHA-256.
#
#   sources/get-orig.sh OUTDIR [CACHEDIR]
#
# Para cada línea de sources/tlania-sounds-es-mx.sha256 el tarball se toma de CACHEDIR
# (por omisión OUTDIR/upstream), de TLANIA_SOUNDS_DIR, o se descarga allí desde el lanzamiento
# v1.0.0 de github.com/tlaniapbx/tlania-sounds-es-mx; después se ejecuta `sha256sum --check --strict`
# sobre todos ellos y cualquier discrepancia detiene el script antes de escribir nada más. Después:
#   OUTDIR/tlania-sounds-es-mx_<V>.orig.tar.gz              conjunto core, GSM (tarball principal)
#   OUTDIR/tlania-sounds-es-mx_<V>.orig-core-<F>.tar.gz     conjunto core, formato <F> (ulaw, alaw, g722)
#   OUTDIR/tlania-sounds-es-mx_<V>.orig-extra-<F>.tar.gz    conjunto extra, formato <F> (gsm, ulaw, alaw, g722)
#   OUTDIR/tlania-sounds-es-mx-<V>/                         el árbol desempaquetado más debian/
# <V> es la parte upstream de la versión en debian/changelog. El árbol se organiza como lo
# organiza dpkg-source -x. Después de este paso la construcción no necesita red:
#   cd OUTDIR/tlania-sounds-es-mx-<V> && dpkg-buildpackage -us -uc
#
# El lanzamiento es privado: una descarga necesita un token de GitHub con acceso de lectura al
# repositorio en TLANIA_SOUNDS_TOKEN (se envía solo a api.github.com, desde un archivo de encabezados, nunca
# en la línea de comandos). Sin él, coloque los tarballs en CACHEDIR o apunte TLANIA_SOUNDS_DIR
# a un directorio que los contenga (p. ej. el directorio dist/ de una copia de trabajo de APBX), desde donde
# se copian a CACHEDIR. La verificación SHA-256 se aplica sin importar el origen.
set -eu

REPO=tlaniapbx/tlania-sounds-es-mx
RELEASE=v1.0.0

top=$(cd "$(dirname "$0")/.." && pwd)
sums=$top/sources/tlania-sounds-es-mx.sha256
[ $# -ge 1 ] || { sed -n '2,/^set /p' "$0" | sed '$d; s/^# \{0,1\}//' >&2; exit 2; }
out=$1
mkdir -p "$out"
out=$(cd "$out" && pwd)
cache=${2:-$out/upstream}
mkdir -p "$cache"

version=$(sed -n '1s/^tlania-sounds-es-mx (\([^)]*\)).*/\1/p' "$top/debian/changelog")
[ -n "$version" ] || { echo "get-orig: cannot read the version from debian/changelog" >&2; exit 1; }
upstream=${version%-*}
upstream=${upstream#*:}
src=tlania-sounds-es-mx_$upstream

# Nombre en Debian de cada tarball: el conjunto core GSM es el tarball principal y el resto son componentes
# (se ejecuta en el shell del llamador: no debe establecer la variable de bucle f)
orig_of() {
    case $1 in
        apbx-core-sounds-es-gsm-current.tar.gz) echo "$src.orig.tar.gz" ;;
        apbx-core-sounds-es-*-current.tar.gz)
            fmt=${1#apbx-core-sounds-es-}; echo "$src.orig-core-${fmt%-current.tar.gz}.tar.gz" ;;
        apbx-extra-sounds-es-*-current.tar.gz)
            fmt=${1#apbx-extra-sounds-es-}; echo "$src.orig-extra-${fmt%-current.tar.gz}.tar.gz" ;;
        *) return 1 ;;
    esac
}

# descarga el recurso del lanzamiento $1 en $2
fetch() {
    if [ -z "${TLANIA_SOUNDS_TOKEN:-}" ]; then
        echo "get-orig: $1 is not in $cache: set TLANIA_SOUNDS_TOKEN (private release of $REPO) or TLANIA_SOUNDS_DIR" >&2
        return 1
    fi
    # el token va en un archivo de encabezados, nunca en la línea de comandos (ps)
    hdr=$(mktemp)
    (umask 077; printf 'Authorization: Bearer %s\n' "$TLANIA_SOUNDS_TOKEN" > "$hdr")
    api=https://api.github.com/repos/$REPO/releases/tags/$RELEASE
    asset=$(curl -fsSL --retry 5 -H "@$hdr" "$api" |
        python3 -c 'import json, sys
for a in json.load(sys.stdin)["assets"]:
    if a["name"] == sys.argv[1]: print(a["url"])' "$1") || asset=
    if [ -z "$asset" ]; then
        rm -f "$hdr"; echo "get-orig: $1 is not an asset of $REPO $RELEASE" >&2; return 1
    fi
    rc=0
    curl -fsSL --retry 5 --retry-delay 5 -H "@$hdr" -H 'Accept: application/octet-stream' \
        -o "$2" "$asset" || rc=$?
    rm -f "$hdr"
    return $rc
}

files=$(awk 'NF == 2 {print $2}' "$sums")
for f in $files; do
    orig_of "$f" >/dev/null || { echo "get-orig: no orig name for $f" >&2; exit 1; }
    [ -f "$cache/$f" ] && continue
    if [ -n "${TLANIA_SOUNDS_DIR:-}" ] && [ -f "$TLANIA_SOUNDS_DIR/$f" ]; then
        echo "get-orig: copying $f from $TLANIA_SOUNDS_DIR"
        cp "$TLANIA_SOUNDS_DIR/$f" "$cache/$f"
        continue
    fi
    echo "get-orig: downloading $f ($REPO $RELEASE)"
    fetch "$f" "$cache/$f.part"
    mv "$cache/$f.part" "$cache/$f"
done
echo "get-orig: checking $sums"
(cd "$cache" && sha256sum --check --strict "$sums")

for f in $files; do
    cp -p "$cache/$f" "$out/$(orig_of "$f")"
done

# Se desempaqueta como dpkg-source: los tarballs de APBX no tienen directorio superior, por lo que cada uno se desempaqueta
# tal cual (el principal en la raíz del árbol, un componente en su propio directorio).
tree=$out/tlania-sounds-es-mx-$upstream
rm -rf "$tree"
mkdir -p "$tree"
tar -xf "$out/$src.orig.tar.gz" -C "$tree"
for f in "$out/$src".orig-*.tar.gz; do
    comp=${f##*.orig-}
    comp=${comp%.tar.gz}
    mkdir -p "$tree/$comp"
    tar -xf "$f" -C "$tree/$comp"
done
cp -a "$top/debian" "$tree/"
echo "get-orig: source tree ready in $tree"
