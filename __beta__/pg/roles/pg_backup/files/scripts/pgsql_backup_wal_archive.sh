#!/bin/bash
#Загрузка значений по умолчанию
source /etc/tools/backup/backup.conf

#Загрузка значений из конфига, переназначат заданные выше
myname=`echo "$(basename $0)"| sed s/'\\.sh'//g`
if [ -f /etc/tools/backup/$myname.conf ]; then source /etc/tools/backup/$myname.conf; fi

log_file="$log_dir/backup_$myname.log"
test_file="$test_file_prefix$myname"
status_file="$status_dir/${myname^^}"
hostname=`hostname| awk -F '.' {'print $1'}`
backup_name="`date +%F-%H%M-`$hostname-$myname"
backups_dest_dir=$backups_dir/$project_name/$hostname/wal_archive

#Загрузка финкций
source /etc/tools/backup/backup_tools.sh

#Остановка и очистка статус-файла, если это слейв
if [ -f /var/lib/pgsql/`psql --version |awk {'print $3'} | awk -F '.' {'print $1'}`/data/standby.signal ]; then rm -rf $status_file; exit 0; fi

#Остановка и очистка статус-файла, если нет папки с вал-архивами
if [ ! -d $wal_archive_local_dir/ ]; then rm -rf $status_file; exit 0; fi

timeout $timeout mkdir -p $status_dir $log_dir $backups_dest_dir

log "######### start backup $myname #########"
if ! check_share $backups_dest_dir; then echo 'share error' > $status_file; log 'share error'; exit 1; fi
if ! check_space $backups_dest_dir; then echo 'no space on device' > $status_file; log 'no space on device'; exit 1; fi
if ! timeout $long_operations_timeout rsync -azv $wal_archive_local_dir/ $backups_dest_dir/; then log "rsync error"; echo 'rsync error' > $status_file; exit 1; fi
echo 'ok' > $status_file
log 'complete'
echo "" >> $log_file
cat $status_file
