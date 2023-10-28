#!/bin/bash

# Backup_db - Резервное копирование баз данных с удалением старых копий.

NORMAL="$(echo -e '\033[0;39m')"
BLUE="$(echo -e '\033[1;34m')"
CYAN="$(echo -e '\033[1;36m')"
GREEN="$(echo -e '\033[1;32m')"
MAGENTA="$(echo -e '\033[1;35m')"
RED="$(echo -e '\033[1;31m')"
YELLOW="$(echo -e '\033[1;33m')"

DB_BACKUP_NAME=backup_db
DB_BACKUP_TABLE=backup

TARGETDIR=/mnt/BACKUP/web-service/etp.atbmarket.com
MARKERFILE=DO_NOT_DELETE.txt
DAYD=180

DATADIR=$TARGETDIR/`date +%Y-%m-%d`/DB

EXCLUDED_DB=(
 information_schema
 performance_schema
)

TIME_START=`date '+%Y-%m-%d %H:%M:%S'`
UNIXTIME_START=`date "+%s"`

if [ ! -f $TARGETDIR/$MARKERFILE ]; then
    QUERY="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE (time_start_bk, status_bk, mode_bk, error_bk) VALUES ('$TIME_START','$RESULT_BACKUP','$DB_BACKUP_MODE','ERROR!!! Backup server not mount');" ; 
    mysql -D $DB_BACKUP_NAME -e "$QUERY";
	echo $RED"ERROR!!! Backup server not mount "$NORMAL
	exit 1
fi

if [ ! -d "$DATADIR" ]; then
    mkdir -p $DATADIR
fi

dblist=`mysql -e "show databases" | sed -n '2,$ p'`
for db in $dblist; do
	if [[ ! " ${EXCLUDED_DB[@]} " =~ " ${db} " ]]; then
	    mysqldump --routines --compact --no-create-db -v $db | gzip --best > $DATADIR/$db-`date +%F--%H-%M`.sql.gz
	    if [[ $? -gt 0 ]]; then 
		    QUERY="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE (time_start_bk, status_bk, mode_bk, error_bk) VALUES ('$TIME_START','0','$DB_BACKUP_MODE','ERROR!!! Dumping database [$db] failed. ');" ;
    		mysql -D $DB_BACKUP_NAME -e "$QUERY";
			echo $RED"ERROR!!! Dumping database [$db] failed. "$NORMAL
  			exit 1
 		fi
 	fi
done
find $TARGETDIR -name '*.gz' -type f -atime +$DAYD -delete 
find $TARGETDIR -type d -empty -exec rmdir {} \;

SQL2="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE \
                (time_start_bk, time_stop_bk,    duration_bk,        size_bk,        status_bk,           mode_bk, location_bk) VALUES \
                ('$TIME_START', '$TIME_STOP', '$LONG_BACKUP', '$BACKUP_SIZE', '$RESULT_BACKUP', '$DB_BACKUP_MODE', '$BAC_DIR');"

/usr/bin/mysql -D $DB_BACKUP_NAME -e "$SQL2"
echo $GREEN"OK!!!"$NORMAL && exit 0

# Создание базы для внесения данных о резервном копировании
#
#SQL> CREATE DATABASE backup_db;
#SQL> USE backup_db;
#SQL> CREATE TABLE backup (id MEDIUMINT NOT NULL AUTO_INCREMENT Primary key, time_start_bk DATETIME, time_stop_bk DATETIME, duration_bk int(10), size_bk BIGINT(20), status_bk int(1), mode_bk VARCHAR(20), error_bk VARCHAR(200), location_bk VARCHAR(200));
#SQL> DESCRIBE backup;






