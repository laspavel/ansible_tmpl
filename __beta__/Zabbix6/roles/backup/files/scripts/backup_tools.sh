log() {
  text=$1
  echo "`date "+%FT%T"` $text" >> $log_file
  echo "`date "+%FT%T"` $text"
}

check_share() {
  exit_code=0
  test_dir=$1
  mount_point=`timeout $timeout stat -c %m "$test_dir"`
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [[ $mount_point != '/' ]] && grep  "$mount_point.*cifs" /etc/fstab > /dev/null ; then
    timeout $timeout mount |grep  "on $mount_point type cifs " > /dev/null
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  fi
  write_line=`date`
  timeout $timeout echo "$write_line" > $test_dir/$test_file
  read_line=`timeout $timeout cat  $test_dir/$test_file`
  if [[ "$read_line" != "$write_line" ]]; then exit_code="127"; log 'read/write error'; fi
  timeout $timeout rm $test_dir/$test_file
  return $exit_code
}

check_space() {
  exit_code=0
  test_dir=$1
  mount_point=`timeout $timeout stat -c %m "$test_dir"`
  free_GB=`timeout $timeout df -BG  --output='avail' $mount_point |grep G |sed s/G.*//g`
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$need_GB" -gt "$free_GB" ] && [ "$need_GB" -ne "0" ]; then exit_code="64"; log 'no space on device'; fi
  return $exit_code
}

clean_backups() {
  backups_dest_dir=$1
  exit_code=0
  for line in `timeout $long_operations_timeout find $backups_dest_dir -maxdepth 1 -mtime +$days_for_storage -name *$hostname-$myname*`; do
    echo "rm -rf $line"
    rm -rf $line
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  done
  if [ "$exit_code" -ne "0" ]; then log "clean backup error"; else log "clean complete"; fi
  return $exit_code
}

check_backup_size() {
  exit_code=0
  backups_dest_dir=$1
  if [ -d "$backups_dest_dir/$backup_name" ]; then
    backup_size_MB=`timeout $long_operations_timeout du -d0 -BM $backups_dest_dir/$backup_name |grep M |sed s/M.*//g`
  else
    backup_size_MB=`timeout $long_operations_timeout du -d0 -BM $backups_dest_dir/$backup_name* |grep M |sed s/M.*//g`
  fi
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$min_backup_size_MB" -gt "$backup_size_MB" ] && [ "$min_backup_size_MB" -ne "0" ]; then exit_code="64"; log 'backup is too small'; fi
  return $exit_code
}

binary_backup() {
  backups_dest_dir=$1
  exit_code=0
  mkdir -p $backups_dest_dir/$backup_name
  chown -R postgres:postgres $backups_dest_dir/$backup_name
  export PGPASSWORD=$POSTGRES_PASSWORD && sudo -u postgres pg_basebackup --checkpoint=fast -U $POSTGRES_USER  -R -Ft -z -Z5 -D $backups_dest_dir/$backup_name
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$exit_code" -ne "0" ]; then log "binary backup error"; else log "binary backup complete"; fi
  return $exit_code
}


dump_all() {
  backups_dest_dir=$1
  exit_code=0
  mkdir -p $backups_dest_dir
  export PGPASSWORD=$POSTGRES_PASSWORD && pg_dumpall -h localhost -U $POSTGRES_USER | gzip > $backups_dest_dir/$backup_name.gz
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$exit_code" -ne "0" ]; then log "dump_all error"; else log "dump_all complete"; fi
  return $exit_code
}

dump_all_db_dir_format() {
  backups_dest_dir=$1
  exit_code=0
  mkdir -p $backups_dest_dir/$backup_name
  export PGPASSWORD=$POSTGRES_PASSWORD && pg_dumpall -c -g -h localhost -U $POSTGRES_USER > $backups_dest_dir/$backup_name/_globals.sql
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  dblist=`su - postgres  -c 'psql -A -q -t -c "select datname from pg_database"'`
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  for db in $dblist; do
    if [[ $db == "template0" ]]; then continue; fi
    #echo "Dumping $db ... "
    export PGPASSWORD=$POSTGRES_PASSWORD && pg_dump -Fd $db -j$(nproc) -h localhost -U $POSTGRES_USER -f $backups_dest_dir/$backup_name/$db
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
    if [ "$exit_code" -ne "0" ]; then return 1; fi
  done
  if [ "$exit_code" -ne "0" ]; then log "dump bd folders error"; else log "dump db folders complete"; fi
  return $exit_code
}
