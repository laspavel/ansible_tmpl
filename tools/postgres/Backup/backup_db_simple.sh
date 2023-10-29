#!/bin/bash

# Backup_db - Резервное копирование баз данных с удалением старых копий.

NORMAL="$(echo -e '\033[0;39m')"
BLUE="$(echo -e '\033[1;34m')"
CYAN="$(echo -e '\033[1;36m')"
GREEN="$(echo -e '\033[1;32m')"
MAGENTA="$(echo -e '\033[1;35m')"
RED="$(echo -e '\033[1;31m')"
YELLOW="$(echo -e '\033[1;33m')"

POSTGRES_USER=postgres
POSTGRES_PASSWORD=azKl59jshY

TARGETDIR=/var/lib/pgsql/backup/Dump
MARKERFILE=DO_NOT_DELETE.txt
DAYD=7

DATADIR=$TARGETDIR/`date +%Y-%m-%d`

let ResultCode=0

#if [ ! -f $TARGETDIR/$MARKERFILE ]; then
#	echo $RED"ERROR!!! Backup server not mount "$NORMAL
#	exit 1
#fi

if [ ! -d "$DATADIR" ]; then
    mkdir -p $DATADIR
fi

dblist=`su - postgres  -c 'psql -A -q -t -c "select datname from pg_database"'`
for db in $dblist; do
    echo "Dumping $db ... "
    export PGPASSWORD=$POSTGRES_PASSWORD && pg_dump -h localhost -U $POSTGRES_USER $db | gzip > $DATADIR/$db.gz
    let ResultCode=ResultCode+$?
done

find $TARGETDIR -name '*.gz' -type f -atime +$DAYD -delete 
find $TARGETDIR -type d -empty -exec rmdir {} \;
echo $GREEN"OK!!!"$NORMAL && exit 0

if [[ $ResultCode -gt 0 ]]; then
  echo "ERROR" > $STATUS
    else echo "OK" > $STATUS
  exit 1;
fi;









