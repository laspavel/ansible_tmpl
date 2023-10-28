#!/bin/bash
if [ -f /var/lib/pgsql/`psql --version |awk {'print $3'} | awk -F '.' {'print $1'}`/data/standby.signal ]; then exit 0; fi

myname=`echo "$(basename $0)"| sed s/'\\.sh'//g`

#Загрузка значений по умолчанию
source /etc/tools/backup/backup.conf
#Загрузка значений из конфига, переназначат заданные выше
if [ -f /etc/tools/backup/$myname.conf ]; then source /etc/tools/backup/$myname.conf; fi
#Загрузка финкций
source /etc/tools/backup/backup_tools.sh

log_file="$log_dir/backup_$myname.log"
test_file="$test_file_prefix$myname"
hostname=`hostname| awk -F '.' {'print $1'}`
backup_name="`date +%F-%H%M-`$hostname-$myname"
backups_dest_dir=$backups_dir/$project_name/$hostname
status_file="$status_dir/${myname^^}"
timeout $timeout mkdir -p $status_dir
timeout $timeout mkdir -p $log_dir
timeout $timeout mkdir -p $backups_dest_dir

log "######### start backup $myname #########"
if ! check_share $backups_dest_dir; then echo 'share error' > $status_file; exit 1; fi
if ! check_space $backups_dest_dir; then echo 'no space on device' > $status_file; exit 1; fi
#if ! tar_dir $backups_dest_dir; then echo 'backup error' > $status_file; exit 1; fi
#if ! mysql_dump $backups_dest_dir; then echo 'backup error' > $status_file; exit 1; fi
#if ! pgsql_binary_backup $backups_dest_dir; then echo 'backup error' > $status_file; exit 1; fi
#if ! pgsql_dump_all $backups_dest_dir; then echo 'backup error' > $status_file;; exit 1; fi
#if ! pgsql_dump_all_db_dir_format $backups_dest_dir; then echo 'backup error' > $status_file; exit 1; fi
#if ! check_backup_size $backups_dest_dir; then echo 'backup is too small' > $status_file; exit 1; fi
if ! clean_backups $backups_dest_dir; then echo 'clean backups error' > $status_file; exit 1; fi
echo 'ok' > $status_file
log 'complete'
echo "" >> $log_file
cat $status_file
