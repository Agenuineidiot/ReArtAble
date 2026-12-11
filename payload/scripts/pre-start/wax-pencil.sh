#!/bin/sh
set -eu
# Xovi copies this unit directory into its private xochitl configuration.
# Build and trial-renderer hashes prevent an OS update from selecting an older app.
root=/home/root/xovi
file=$root/services/xochitl.service/92-wax-pencil.conf
renderer=$root/exthome/wax-pencil/renderer
stock=$(sha256sum /usr/bin/xochitl)
patched=$(sha256sum "$renderer" 2>/dev/null || true)
case "$stock:$patched" in
    9a1391c4a2d26c1c364de078d37773f0464da296039097e88e475ecf807bb6b4*:*432d46133cfe4a329811e298f6b37912e24556adda9591afa568d638dff851f5*)
        printf '[Service]\nBindReadOnlyPaths=%s:/usr/bin/xochitl\n' "$renderer" > "$file.next"
        mv "$file.next" "$file"
        ;;
    *) rm -f "$file" ;;
esac