#!/bin/bash

if [ -f ../.env ]
then
  export $(cat ../.env | sed 's/#.*//g' | xargs)
fi

BACKUP_DIR=/backup/$ZONE-$CLIENTID-$VERS
DAYSTORETAINBACKUP=2

function sendtotelegram() {
 chat="$1"
 message="$2"
 token='828509220:AAFRfrbT84C6xmQS89IemP1pp5EoyuapAdo'
 curl -s --header 'Content-Type: application/json' --request 'POST' --data "{\"chat_id\":\"${chat}\",\"text\":\"${message}\"}" "https://api.telegram.org/bot${token}/sendMessage"
}

let ResultCode=0
TIMESTAMP=`date +%F-%H%M`
BACKUP_NAME="pgsql-$TIMESTAMP"

mkdir -p $BACKUP_DIR/$BACKUP_NAME
let ResultCode=ResultCode+$?

cd $BACKUP_DIR/$BACKUP_NAME
let ResultCode=ResultCode+$?

docker exec $ZONE-$CLIENTID-$VERS-pgsql bash -c "cd $BACKUP_DIR && export PGPASSWORD=$POSTGRES_PASSWORD && pg_basebackup -U $POSTGRES_USER  -R -Ft -z -D $BACKUP_DIR/$BACKUP_NAME"
let ResultCode=ResultCode+$?

docker exec $ZONE-$CLIENTID-$VERS-pgsql bash -c "cd $BACKUP_DIR && export PGPASSWORD=$POSTGRES_PASSWORD && pg_dump -U $POSTGRES_USER  melofone2 | gzip  > $BACKUP_DIR/$BACKUP_NAME/melofone2.sql.gz"
let ResultCode=ResultCode+$?

if [[ $ResultCode -gt 0 ]];then
  sendtotelegram "-384166165" "$ZONE-$CLIENTID-$VERS: PGSQL backup failed. ResultCode: $ResultCode"
  exit 1;
fi;

find $BACKUP_DIR/pgsql* -mtime +$DAYSTORETAINBACKUP -exec rm {} \;
find $BACKUP_DIR/pgsql* -mtime +$DAYSTORETAINBACKUP -type d -exec rmdir {} \;
chmod -Rf 644 $BACKUP_DIR/pgsql-*
