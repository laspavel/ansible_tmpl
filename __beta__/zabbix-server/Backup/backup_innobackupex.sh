#!/bin/bash

#time innobackupex --user=root --password=197385 --parallel=8 --compress --compress-threads=4 /var/BACKUP_DB/

#time innobackupex --user=root --password=197385 --parallel=8 /mnt/BACKUP_ZABBIX/BACKUP_DB/
#innobackupex --user=root --password=197385 --parallel=8 --compress --compress-threads=4 /mnt/BACKUP_ZABBIX/
innobackupex --user=root --password=8eC16FN61q6i --parallel=8 --compress --compress-threads=4 /BACKUP/FULL_BACKUP
