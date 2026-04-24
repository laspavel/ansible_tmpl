#!/bin/bash

SWAPFILE=/swapfile
SWAPSIZE=$1

set -euo pipefail
set -o errtrace

LOG_FILE=make_swapfile.ERR

exec > >(awk '{ print strftime("%Y-%m-%d %H:%M:%S - "), $0; fflush(); }' >> "$LOG_FILE") 2>&1
trap 'rc=$?; if [ $rc -ne 0 ]; then echo "[ERROR $rc] Last command failed: $BASH_COMMAND"; fi' ERR

if [ "$SWAPSIZE" -gt 0 ] && [ "$SWAPSIZE" -le 80 ]; then
    calculat() { awk "BEGIN{ print $* }" ;}

    SWAPSIZEBYTE=$(calculat $SWAPSIZE*1048576)
    dd if=/dev/zero of=$SWAPFILE bs=1024 count=$SWAPSIZEBYTE
    chmod 600 $SWAPFILE
    mkswap $SWAPFILE
    swapon $SWAPFILE
    swapon --show

    if ! grep -q "$SWAPFILE" /etc/fstab; then
        echo "$SWAPFILE none swap sw 0 0" | tee -a /etc/fstab
    fi
fi

rm -f "$LOG_FILE"