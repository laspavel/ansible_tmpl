#!/bin/bash

DB_USER=root
DB_PASS=8eC16FN61q6i
DB_NAME="zabbix"

NAME_DATE=`date +'%F'`
NAME_HOUR=`date +'%H-%M'`;
NAME_HOME="/BACKUP/BACKUP_CONFIG/bak"
BAC_DIR=$NAME_HOME/$NAME_DATE
STORE_DAYS=30

  find $NAME_HOME/* -mmin +$((24*$STORE_DAYS*60-60)) -exec rm -rf {} \;

  /bin/mkdir -p $BAC_DIR"_"$NAME_HOUR
  /BACKUP/BACKUP_CONFIG/zabbix-mysql-dump -x -q -d $DB_NAME -u $DB_USER -p $DB_PASS -o $BAC_DIR"_"$NAME_HOUR
  /usr/bin/tar -cJf $BAC_DIR"_"$NAME_HOUR/etc_$NAME_DATE'_'$NAME_HOUR.tar.xz /etc

#  for i in `mysql -u $DB_USER -p$DB_PASS -e'show databases;' | grep -vE "information_schema|mysql|Database|performance_schema"`; do mysqldump -u $DB_USER -p$DB_PASS $i > $BAC_DIR"_"$NAME_HOUR/$NAME_DATE"_"$NAME_HOUR-$i.sql;gzip $BAC_DIR"_"$NAME_HOUR/$NAME_DATE"_"$NAME_HOUR-$i.sql;done
#  find $NAME_HOME/* -mtime +30 -exec rm -rf {} \;
