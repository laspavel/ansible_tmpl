#!/bin/bash
df_output=/tmp/df
operation_timeout=1800
max_iters=3
if [[ ! -f /usr/bin/fusermount ]]; then echo "fusermount not install, error"; exit 1; fi
for (( iter=1; iter<=$max_iters; iter++ )); do
  timeout $operation_timeout df -h > $df_output 2>&1
  if ! grep "^df:" $df_output; then echo "ok"; exit 0; fi
  echo "remounting shares, iteration $iter..."
  for share in `cat $df_output |grep "^df:" |awk -F ": " '{print $2}' |sed s/"^."//g |sed s/".$"//g`; do
    echo "umount share $share"
    timeout $operation_timeout fusermount -u -z $share
  done
  timeout $operation_timeout mount -a
done
timeout $operation_timeout df -h > $df_output 2>&1
if ! grep "^df:" $df_output; then echo "ok"; exit 0; else echo "max remount iteration, remount error"; exit 1; fi
