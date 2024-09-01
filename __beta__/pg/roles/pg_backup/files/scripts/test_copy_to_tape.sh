#!/bin/bash
#Загрузка значений по умолчанию
source /etc/tools/backup/backup.conf

#Загрузка значений из конфига, переназначат заданные выше
myname=`echo "$(basename $0)"| sed s/'\\.sh'//g`
if [ -f /etc/tools/backup/$myname.conf ]; then source /etc/tools/backup/$myname.conf; fi

log_file="$log_dir/backup_$myname.log"
status_file="$status_dir/COPY_TO_TAPE"
test_file="$test_file_prefix$myname"
hostname=`hostname| awk -F '.' {'print $1'}`
backup_name="`date +%F-%H%M-`$hostname-$myname"
tape_dir=$backups_dir/to_tape/$project_name/$hostname/week/

#Загрузка финкций
source /etc/tools/backup/backup_tools.sh
ver=`psql --version |awk {'print $3'} | awk -F '.' {'print $1'}`
#Остановка и очистка статус-файла, если это слейв
if [ -f /var/lib/pgsql/$ver/data/standby.signal ]; then rm -rf $status_file; exit 0; fi
#Остановка и очистка статус-файла, если сервер не бєкапился на ленту
if [ ! -d $tape_dir ]; then rm -rf $status_file; exit 0; fi
if [ `timeout $long_operations_timeout find $tape_dir -daystart -maxdepth 1 -mtime +$((days_for_week_backup_storage + 3)) | wc -l` -ne '0' ]; then echo "copy to tape error" > $status_file; else echo "ok" > $status_file; fi
timeout $timeout find $tape_dir -empty -type d -delete
cat $status_file
