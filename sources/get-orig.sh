#!/bin/sh
# Prepares the Debian source tree of tlania-sounds-es-mx (format 3.0 (quilt), decision D41):
# the eight voice tarballs named in sources/tlania-sounds-es-mx.sha256 become the orig
# tarballs, byte for byte, after their SHA-256 is checked.
#
#   sources/get-orig.sh OUTDIR [CACHEDIR]
#
# For every line of sources/tlania-sounds-es-mx.sha256 the tarball is taken from CACHEDIR
# (default OUTDIR/upstream), from TLANIA_SOUNDS_DIR, or downloaded there from release
# v1.0.0 of github.com/tlaniapbx/tlania-sounds-es-mx; then `sha256sum --check --strict` runs
# on all of them and any mismatch stops the script before anything else is written. Then:
#   OUTDIR/tlania-sounds-es-mx_<V>.orig.tar.gz              core set, GSM (main tarball)
#   OUTDIR/tlania-sounds-es-mx_<V>.orig-core-<F>.tar.gz     core set, format <F> (ulaw, alaw, g722)
#   OUTDIR/tlania-sounds-es-mx_<V>.orig-extra-<F>.tar.gz    extra set, format <F> (gsm, ulaw, alaw, g722)
#   OUTDIR/tlania-sounds-es-mx-<V>/                         the unpacked tree plus debian/
# <V> is the upstream part of the version in debian/changelog. The tree is laid out as
# dpkg-source -x lays it out. After this step the build needs no network:
#   cd OUTDIR/tlania-sounds-es-mx-<V> && dpkg-buildpackage -us -uc
#
# The release is private: a download needs a GitHub token with read access to the
# repository in TLANIA_SOUNDS_TOKEN (sent only to api.github.com, from a header file, never
# on a command line). Without one, put the tarballs in CACHEDIR or point TLANIA_SOUNDS_DIR
# at a directory that holds them (e.g. the dist/ directory of an APBX checkout), from where
# they are copied into CACHEDIR. The SHA-256 check applies whatever the origin.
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

# Debian name of each tarball: the core GSM set is the main tarball, the rest are components
# (runs in the caller's shell: it must not set the loop variable f)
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

# download the release asset $1 to $2
fetch() {
    if [ -z "${TLANIA_SOUNDS_TOKEN:-}" ]; then
        echo "get-orig: $1 is not in $cache: set TLANIA_SOUNDS_TOKEN (private release of $REPO) or TLANIA_SOUNDS_DIR" >&2
        return 1
    fi
    # the token goes in a header file, never on a command line (ps)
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

# Unpack like dpkg-source: the APBX tarballs have no top directory, so each one is unpacked
# as it is (the main one at the top of the tree, a component in its own directory).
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
