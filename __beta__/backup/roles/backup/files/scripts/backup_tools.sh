log() {
  text=$1
  echo "`date "+%FT%T"` $text" >> $log_file
  echo "`date "+%FT%T"` $text"
}

check_share() {
  exit_code=0
  test_dir=$1
  if grep -q ^[^#].*[[:space:]]$backups_dir[[:space:]]*cifs[[:space:]] /etc/fstab && ! timeout $timeout mount |grep  "on $backups_dir type cifs " > /dev/null; then
    timeout $timeout mount $backups_dir
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; log "can not mount $backups_dir"; else log "mount $backups_dir"; fi; done
  fi
  mount_point=`timeout $timeout stat -c %m "$test_dir"`
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [[ $mount_point != '/' ]] && grep ^[^#].*[[:space:]]$mount_point[[:space:]]*cifs[[:space:]] /etc/fstab > /dev/null ; then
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
  for line in `timeout $long_operations_timeout find $backups_dest_dir -daystart -maxdepth 1 -mtime +$((days_for_storage - 1)) -name *$hostname-$myname*`; do
    echo "rm -rf $line"
    rm -rf $line
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  done
  if [ "$exit_code" -ne "0" ]; then log "clean $backups_dest_dir error"; else log "clean $backups_dest_dir complete"; fi
  return $exit_code
}

clean_bacups_by_col() {
  backups_dest_dir=$1
  exit_code=0
  backups_sorted_by_date=`timeout $long_operations_timeout find $backups_dest_dir -daystart -maxdepth 1 -name *$hostname-$myname* -printf '%T+ %p\n' | sort| awk '{print $2}'`
  for line in $backups_sorted_by_date; do
    echo "rm -rf $line"
    rm -rf $line
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  done
  if [ "$exit_code" -ne "0" ]; then log "clean $backups_dest_dir error"; else log "clean $backups_dest_dir complete"; fi
  return $exit_code
}

clean_and_rotate_backups() {
  backups_dest_dir=$1
  exit_code=0
  week_bacups_dir=$backups_dest_dir/week/
  for line in `timeout $long_operations_timeout find $backups_dest_dir -daystart -maxdepth 1 -mtime +$((days_for_storage - 1)) -name *$hostname-$myname*`; do
    echo "rm -rf $line"
    rm -rf $line
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  done
  if [ "$exit_code" -ne "0" ]; then log "clean $backups_dest_dir error"; else log "clean $backups_dest_dir complete"; fi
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

pgsql_binary_backup() {
  backups_dest_dir=$1
  exit_code=0
  mkdir -p $backups_dest_dir/$backup_name
  chown -R postgres:postgres $backups_dest_dir/$backup_name
  export PGPASSWORD=$POSTGRES_PASSWORD && sudo -u postgres pg_basebackup --checkpoint=fast -U $POSTGRES_USER  -R -Ft -z -Z5 -D $backups_dest_dir/$backup_name
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$exit_code" -ne "0" ]; then log "binary backup error"; else log "binary backup complete"; fi
  return $exit_code
}


pgsql_dump_all() {
  backups_dest_dir=$1
  exit_code=0
  mkdir -p $backups_dest_dir
  export PGPASSWORD=$POSTGRES_PASSWORD && pg_dumpall -h localhost -U $POSTGRES_USER | gzip > $backups_dest_dir/$backup_name.gz
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$exit_code" -ne "0" ]; then log "pgsql_dump_all error"; else log "pgsql_dump_all complete"; fi
  return $exit_code
}

pgsql_dump_database() {
  backups_dest_dir=$1
  database=$2
  exit_code=0
  mkdir -p $backups_dest_dir
  export PGPASSWORD=$POSTGRES_PASSWORD && pg_dump -h localhost -U $POSTGRES_USER $pg_database | gzip > $backups_dest_dir/$backup_name-$pg_database.sql.gz
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$exit_code" -ne "0" ]; then log "pgsql_dump_all error"; else log "pgsql_dump_all complete"; fi
  return $exit_code
}

pgsql_dump_all_db_dir_format() {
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

pgsql_backup_wal_archive() {
  backups_dest_dir=$1
  exit_code=0
  mkdir -p $backups_dest_dir/pgsql_wal_archive/
  rsync -azv /var/lib/pgsql_wal_archive/ $backups_dest_dir/pgsql_wal_archive/
  for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  if [ "$exit_code" -ne "0" ]; then log "pgsql_backup_wal_archive error"; else log "pgsql_backup_wal_archive complete"; fi
  return $exit_code
}

clean_wal_archive_backups() {
  backups_dest_dir=$1
  exit_code=0
  for line in `timeout $long_operations_timeout find $backups_dest_dir/pgsql_wal_archive/ -daystart -mtime +$((days_for_storage - 1)) -name *$hostname-$myname*`; do
    echo "rm -rf $line"
    rm -rf $line
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
  done
  if [ "$exit_code" -ne "0" ]; then log "clean $backups_dest_dir/pgsql_wal_archive/ error"; else log "clean $backups_dest_dir/pgsql_wal_archive/ complete"; fi
  return $exit_code
}


mysql_dump() {
  exit_code=0
  backups_dest_dir=$1
  if [ -z $included_db ]; then included_db=( $(mysql -e "show databases" | sed -n '2,$ p') ); fi
  for db in ${included_db[@]}; do
    if [[ ! " ${excluded_db[@]} " =~ " ${db} " ]]; then
      timeout $timeout mkdir -p $backups_dest_dir/$backup_name
      for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; log "error create backup dir"; fi; done
      echo "dumping $db ..."
      mysqldump $db | gzip --best > $backups_dest_dir/$backup_name/$db-`date +%F--%H-%M`.sql.gz
      for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; log "error dumping $db"; fi; done
    fi
  done
  if [ "$exit_code" -ne "0" ]; then return 1; fi
  return $exit_code
}

tar_dir() {
  current_path=`pwd`
  exit_code=0
  backups_dest_dir=$1
  if [[ "${#dirs_for_tar[*]}" == "1" ]]; then
    cd ${dirs_for_tar[0]}
    timeout $long_operations_timeout tar --exclude={$exclude_for_tar_dirs} -czvf $backups_dest_dir/$backup_name.tar.gz *
    for code in "${PIPESTATUS[@]}"; do if [ "$code" -gt "1" ]; then echo $code; exit_code="$code"; fi; done
  else
    for dir_for_tar in ${dirs_for_tar[@]}; do
      cd $dir_for_tar
      for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
      archive_name=`echo $dir_for_tar |sed s/"\\/"/"_"/g |sed s/^_//g |sed  s/_$//g`.tar.gz
      for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
      timeout $timeout mkdir -p $backups_dest_dir/$backup_name/
      for code in "${PIPESTATUS[@]}"; do if [ "$code" -ne "0" ]; then exit_code="$code"; fi; done
      timeout $long_operations_timeout tar --exclude={$exclude_for_tar_dirs} -czvf $backups_dest_dir/$backup_name/$archive_name *
      for code in "${PIPESTATUS[@]}"; do if [ "$code" -gt "1" ]; then echo $code; exit_code="$code"; fi; done
      if [ "$exit_code" -ne "0" ]; then return 1;  log "error backuping $dir_for_tar"; fi
    done
    cd $current_path
  fi
  return $exit_code
}
