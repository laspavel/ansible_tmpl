#!/bin/bash
if [[ ! -f /usr/bin/fusermount ]]; then echo "fusermount not install, error"; exit 1; fi
operation_timeout=30
max_iters=3
cat /etc/fstab |grep cifs |grep -v '^#' |awk '{print $2}' |sort -u > /tmp/need_shres
for (( iter=1; iter<=$max_iters; iter++ )); do
  mount -t cifs |awk -F 'on ' '{print $2}' |awk -F ' type' '{print $1}' |sort -u > /tmp/current_shres
  #if diff -q /tmp/current_shres /tmp/need_shres  > /dev/null; then echo 'all shares mounted'; else echo 'ne ok'; fi
  exit_code=0
  IFS=$'\n'
  for share in `cat /tmp/need_shres`; do
    if ! grep -q "^$share\$" /tmp/current_shres; then
      echo "share $share is not mount; mounting.."
      if timeout $operation_timeout mount "$share" > /dev/null 2>&1; then echo "share $share is mounted"; else echo "error mounting $share"; exit_code=2; continue; fi
    fi
    if ! timeout $operation_timeout ls "$share/" > /dev/null 2>&1; then
      echo "share $share unreachable, remount..."
      timeout $operation_timeout fusermount -u -z $share
      if timeout $operation_timeout mount "$share" > /dev/null 2>&1; then echo "share $share is mounted"; else echo "error mounting $share"; exit_code=3; continue; fi
      if ! timeout $operation_timeout ls "$share/" > /dev/null 2>&1; then echo "share $share unreachable"; exit_code=4; fi
    fi
  done
  sleeptime=$(( 2*iter*iter  ))
  if [ "$exit_code" -eq 0 ]; then echo "ok"; exit 0; else echo "attempt $i finished with errors, wait $sleeptime..."; sleep $sleeptime; fi
done
echo "error mounting share, exit"
exit $exit_code

