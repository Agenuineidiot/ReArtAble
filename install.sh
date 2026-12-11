#!/bin/sh
set -eu
cd "$(dirname "$0")"
xovi=/home/root/xovi
state=/home/root/.move-drawing-tools-v1.05
stock=9a1391c4a2d26c1c364de078d37773f0464da296039097e88e475ecf807bb6b4
patched=432d46133cfe4a329811e298f6b37912e24556adda9591afa568d638dff851f5
stop() { echo "Stopped: $*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || stop "Log in to the tablet as root."
[ "$(tr -d '\000' </proc/device-tree/model)" = 'reMarkable Chiappa' ] || stop "This release requires a Paper Pro Move."
[ "$(cat /etc/version)" = 20261028104944 ] || stop "Unsupported firmware build."
echo "$stock  /usr/bin/xochitl" | sha256sum -c - || stop "Unexpected drawing application."
[ -x "$xovi/start" ] && [ -x "$xovi/stock" ] && [ -s "$xovi/extensions.d/qt-resource-rebuilder.so" ] && [ -s "$xovi/exthome/qt-resource-rebuilder/hashtab" ] && [ -f "$xovi/services/xochitl.service/qt-resource-rebuilder.conf" ] || stop "Finish Xovi and Qt Resource Rebuilder setup first."
[ ! -d "$state" ] || stop "An installation record already exists. See Removal in README.md."
sha256sum -c PACKAGE.sha256 >/dev/null || stop "Package verification failed. Download a fresh copy."
generated=exthome/wax-pencil/renderer
drop=services/xochitl.service/92-wax-pencil.conf
for path in "$generated" "$drop" $(cat FILES); do
    [ ! -e "$xovi/$path" ] && [ ! -L "$xovi/$path" ] || stop "Existing file $path. This installer is for a fresh installation."
done
if [ "${1:-}" = --check ]; then echo "Compatibility and package checks passed."; exit 0; fi
[ "$#" = 0 ] || stop "Unknown option."
mkdir -m 700 "$state"
# Record all reserved paths before any live files are copied. A partial install can be removed.
cat FILES > "$state/files"
printf '%s\n' "$generated" "$drop" >> "$state/files"
cp uninstall.sh "$state/uninstall.sh"
cp /usr/bin/xochitl "$state/renderer"
sh renderer-delta.sh "$state/renderer"
echo "$patched  $state/renderer" | sha256sum -c -
mkdir -p "$xovi/exthome/wax-pencil"
chmod 755 "$state/renderer"
mv "$state/renderer" "$xovi/$generated"
while IFS= read -r path; do
    mkdir -p "$xovi/$(dirname "$path")"
    cp "payload/$path" "$xovi/$path"
    case "$path" in scripts/*.sh|exthome/lazy-native/filter) chmod 755 "$xovi/$path";; esac
    cmp "payload/$path" "$xovi/$path"
done < FILES
echo "Installed V1.05. Close your notebook and run /home/root/xovi/start."
