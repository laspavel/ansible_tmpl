#!/bin/bash

/usr/bin/rsync -vz -e 'ssh -i /home/laspavel/.ssh/laspavel-atb' laspavel@b:/home/laspavel/.ssh/config.d/cmdb_hosts /home/laspavel/.ssh/config.d/cmdb_hosts > /tmp/rsync2.log
2>&1
