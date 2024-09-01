#!/bin/bash
#Загрузка значений по умолчанию
source /etc/tools/backup/backup.conf

#Загрузка значений из конфига, переназначат заданные выше
myname=`echo "$(basename $0)"| sed s/'\\.sh'//g`
if [ -f /etc/tools/backup/$myname.conf ]; then source /etc/tools/backup/$myname.conf; fi

log_file="$log_dir/backup_$myname.log"
status_file="$status_dir/CHECK_WAL"
test_file="$test_file_prefix$myname"
hostname=`hostname| awk -F '.' {'print $1'}`
backup_name="`date +%F-%H%M-`$hostname-$myname"
backups_dest_dir=$backups_dir/$project_name/$hostname/day/

#Загрузка финкций
source /etc/tools/backup/backup_tools.sh
ver=`psql --version |awk {'print $3'} | awk -F '.' {'print $1'}`
#Остановка и очистка статус-файла, если это слейв
if [ -f /var/lib/pgsql/$ver/data/standby.signal ]; then rm -rf $status_file; exit 0; fi
timeout $timeout mkdir -p $status_dir $log_dir $backups_dest_dir
if [[ `su - postgres  -c 'psql -A -q -t -c "show archive_mode;"'` != 'on' ]]; then exit 0; fi
if [ `/etc/tools/test_day_wals.sh |wc -l` -ne '0' ]; then echo "wal_error" > $status_file; else echo "ok" > $status_file; fi

cat $status_file
