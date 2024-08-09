#!/bin/bash
ver=`psql --version |awk {'print $3'} | awk -F '.' {'print $1'}`
if [ -f /var/lib/pgsql/$ver/data/standby.signal ]; then exit 0; fi
echo ""
for db in `su postgres -c "psql -t -c 'SELECT datname FROM pg_database' 2>/dev/null" | grep '^ ' |sed s/'^ '//g | grep -v '^template' |grep -v '^postgres' `; do
  echo $db
  su postgres -c "psql -c 'CREATE EXTENSION IF NOT EXISTS pg_repack;' -d $db" 2>/dev/null
done
