#!/bin/sh
set -eu
unit=rm-lazy-pen.service
if systemctl is-active --quiet "$unit"; then exit 0; fi
runner=/home/root/xovi/exthome/lazy-native/runner
systemd-run --collect --unit="$unit" -p "ExecStopPost=/bin/sh $runner restore" /bin/sh "$runner"
