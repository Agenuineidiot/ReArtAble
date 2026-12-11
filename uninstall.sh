#!/bin/sh
set -eu
state=/home/root/.move-drawing-tools-v1.05
[ -s "$state/files" ] || { echo "No V1.05 installation record found."; exit 1; }
# Stop the input helper and restore stock while its pre-stock hook is still installed.
/home/root/xovi/stock
while IFS= read -r path; do
    case "$path" in *..*|/*|'') echo "Invalid installation record"; exit 1;; esac
    rm -f "/home/root/xovi/$path"
done < "$state/files"
rm -f "$state/renderer" "$state/uninstall.sh" "$state/files"
rmdir "$state"
echo "Removed Move Drawing Tools V1.05. The stock drawing app is active."
