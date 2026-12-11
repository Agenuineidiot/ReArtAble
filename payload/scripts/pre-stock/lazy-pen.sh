#!/bin/sh
if systemctl is-active --quiet rm-lazy-pen.service; then
    systemctl stop rm-lazy-pen.service
fi
