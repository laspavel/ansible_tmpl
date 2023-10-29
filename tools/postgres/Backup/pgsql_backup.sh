#!/bin/bash

POSTGRES_USER=postgres
POSTGRES_PASSWORD=azKl59jshY
# BACKUP_DIR="/var/lib/pgsql/backup"
BACKUP_DIR="/mnt/BACKUP/PS-SH-Plus/SH-P01"
DAYSTORETAINBACKUP=4
LOG="/var/log/backup_postgresql.log"

function sendtotelegram() {
chat="$1"
message="$2"
# Bot token
token='0000000000000000000000000000000000'
 curl -s --header 'Content-Type: application/json' --request 'POST' --data "{\"chat_id\":\"${chat}\",\"text\":\"${message}\"}" "https://api.telegram.org/bot${token}/sendMessage"
}

let ResultCode=0
TIMESTAMP=`date +%F-%H%M`
BACKUP_NAME="backup-pgsql-$TIMESTAMP"

mkdir -p $BACKUP_DIR
let ResultCode=ResultCode+$?
echo Mkdir = "$ResultCode"                      >  $LOG

cd $BACKUP_DIR
let ResultCode=ResultCode+$?
echo CD = "$ResultCode"                         >> $LOG

# For PGDump
cd $BACKUP_DIR && export PGPASSWORD=$POSTGRES_PASSWORD && pg_dumpall -h localhost -U $POSTGRES_USER | gzip > $BACKUP_DIR/$BACKUP_NAME.gz
let ResultCode=ResultCode+$?
echo PGdump = "$ResultCode"                     >> $LOG

# For Binary
#cd $BACKUP_DIR && export PGPASSWORD=$POSTGRES_PASSWORD && pg_basebackup -U $POSTGRES_USER  -R -Ft -z -D $BACKUP_DIR/$BACKUP_NAME
cd $BACKUP_DIR && export PGPASSWORD=$POSTGRES_PASSWORD && sudo -u postgres pg_basebackup -U $POSTGRES_USER  -R -Ft -z -D $BACKUP_DIR/$BACKUP_NAME
let ResultCode=ResultCode+$?
echo Binary backup = "$ResultCode"              >> $LOG

find $BACKUP_DIR -mtime +$DAYSTORETAINBACKUP -exec rm {} \;
let ResultCode=ResultCode+$?
echo Remove old file = "$ResultCode"            >> $LOG

#find $BACKUP_DIR -mtime +$DAYSTORETAINBACKUP -type d -exec rmdir {} \;
#find $BACKUP_DIR -type d -empty -exec rm {} \;
for dir in `find $BACKUP_DIR -type d -empty -mtime +$DAYSTORETAINBACKUP`; do rm -rf $dir; done
let ResultCode=ResultCode+$?
echo Remove old directory = "$ResultCode"       >> $LOG

chown postgres:postgres /var/lib/pgsql/backup/ -R
let ResultCode=ResultCode+$?
echo Chown = "$ResultCode"                      >> $LOG

if [[ $ResultCode -gt 0 ]]; then
  echo "ERROR" > /etc/tools/bak_log
    else echo "OK" > /etc/tools/bak_log
  exit 1;
fi;
