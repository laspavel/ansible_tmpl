#!/bin/bash

# Backup_db - Резервное копирование баз данных с удалением старых копий.

POSTGRES_USER=postgres
POSTGRES_PASSWORD=azKl59jshY

TARGETDIR=/var/lib/pgsql/backup/Dump
MARKERFILE=DO_NOT_DELETE.txt
DAYD=4

DATADIR=$TARGETDIR/`date +%Y-%m-%d`
STATUS='/etc/tools/backup/pgbackup_last_status'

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
    export PGPASSWORD=$POSTGRES_PASSWORD && pg_dump -Fd $db -j 6 -h sh-db-main-d01.atbmarket.com -U $POSTGRES_USER -f $DATADIR/$db
    let ResultCode=ResultCode+$?
done

export PGPASSWORD=$POSTGRES_PASSWORD && pg_dumpall -c -g -h sh-db-main-d01.atbmarket.com -U $POSTGRES_USER > $DATADIR/_globals.sql
let ResultCode=ResultCode+$?

find $TARGETDIR -name '*.gz' -type f -atime +$DAYD -delete 
find $TARGETDIR -type d -empty -exec rmdir {} \;

if [ "$ResultCode" -ne "0" ]; then
  echo "1" > $STATUS
    else echo "0" > $STATUS
  exit 1;
fi;
