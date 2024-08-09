#!/bin/bash
#Загрузка значений по умолчанию
source /etc/tools/backup/backup.conf

#Загрузка значений из конфига, переназначат заданные выше
myname=`echo "$(basename $0)"| sed s/'\\.sh'//g`
if [ -f /etc/tools/backup/$myname.conf ]; then source /etc/tools/backup/$myname.conf; fi

log_file="$log_dir/backup_$myname.log"
status_file="$status_dir/PGSQL_BIN"
test_file="$test_file_prefix$myname"
hostname=`hostname| awk -F '.' {'print $1'}`
backup_name="`date +%F-%H%M-`$hostname-$myname"
backups_dest_dir=$backups_dir/$project_name/$hostname/day/

#Загрузка финкций
source /etc/tools/backup/backup_tools.sh

#Остановка и очистка статус-файла, если это слейв
if [ -f /var/lib/pgsql/`psql --version |awk {'print $3'} | awk -F '.' {'print $1'}`/data/standby.signal ]; then rm -rf $status_file; exit 0; fi

timeout $timeout mkdir -p $status_dir $log_dir $backups_dest_dir

log "######### start backup $myname #########"
if ! check_share $backups_dest_dir; then echo 'share error' > $status_file; log 'share error'; exit 1; fi
if ! check_space $backups_dest_dir; then echo 'no space on device' > $status_file; log 'no space on device'; exit 1; fi
if ! pgsql_binary_backup $backups_dest_dir; then echo 'backup error' > $status_file; log 'backup error'; exit 1; fi
if ! clean_backups_by_col $backups_dest_dir $days_for_day_backup_storage; then echo 'clean backups error' > $status_file; log 'clean backups error'; exit 1; fi
if ! clean_backups_by_date_custom $wal_archive_local_dir $days_for_wal_archive_storage; then echo 'clean wal archive error' > $status_file; log 'clean wal archive error'; exit 1; fi
#Очистка временных файлов rsync старше суток
timeout $long_operations_timeout find $wal_archive_backups_dest_dir/ -type f -mtime +1 -regex '.*\.tgz\.......*'  | xargs rm -f
timeout $timeout find $wal_archive_local_dir/ -type f -mtime +1 -regex '.*\.tgz\.......*'  | xargs rm -f
echo 'ok' > $status_file
log 'complete'
echo "" >> $log_file
cat $status_file
