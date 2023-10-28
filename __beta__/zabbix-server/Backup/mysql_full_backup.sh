#!/bin/bash

# --- Блок данных --------------------------------------------------
           DB_USER=root
           DB_PASS=8eC16FN61q6i
         NAME_HOME="/var/BACKUP/FULL_BACKUP"
    DB_BACKUP_NAME=backup_db
   DB_BACKUP_TABLE=backup
    DB_BACKUP_MODE="Full backup"
# Лимит свободного места на диске с бекапами, указывать в Гигабайтах
  FREE_LIMIT_IN_GB=77
# Сколько дней хранить
        STORE_DAYS=2
# Путь к логам
        BACKUP_LOG=/var/log/mariadb/mariadb_backup.log
    BACKUP_LOG_TXT=/var/log/mariadb/backup_txt.log
# ------------------------------------------------------------------

         NAME_DATE=`date +'%F'`
         NAME_HOUR=`date +'%H-%M'`;
          DIR_DATE=`date '+%Y-%m-%d_%H-%M-%S'`
           BAC_DIR=$NAME_HOME/$DIR_DATE
         let "FREE_LIMIT_CONVERT=$FREE_LIMIT_IN_GB*1024*1024"
  FREE_MOUNT_SPACE=`df -k $NAME_HOME | awk {'print $4'} | tail -n1`
     RESULT_BACKUP=0

# Очистка от старых бекапов
  find $NAME_HOME/* -mmin +$((24*$STORE_DAYS*60-120)) -exec rm -rf {} \;
  sleep 10

# Проверка на наличие свободного места
  if [ $FREE_MOUNT_SPACE -lt $FREE_LIMIT_CONVERT  ]; then
     RESULT_BACKUP=0;
        TIME_START=`date '+%Y-%m-%d %H:%M:%S'`                                                              ; \
      SQL_REQUEST1="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE (time_start_bk, status_bk, mode_bk, error_bk) VALUES ('$TIME_START','$RESULT_BACKUP','$DB_BACKUP_MODE','Free space is less than $FREE_LIMIT_IN_GB GiB');" ; \
      /usr/bin/mysql -D $DB_BACKUP_NAME -u$DB_USER -p$DB_PASS -e "$SQL_REQUEST1"                            ; \
         echo ""                                                                           >>$BACKUP_LOG_TXT; \
         echo "----------- $DIR_DATE ---------------------------"                          >>$BACKUP_LOG_TXT; \
         echo "Backup status         : $RESULT_BACKUP"                                     >>$BACKUP_LOG_TXT; \
         echo "Error                 : Free space is less than "$FREE_LIMIT_IN_GB "GiB"    >>$BACKUP_LOG_TXT; \
         echo "-----------------------------------------------------------"                >>$BACKUP_LOG_TXT; \
     exit
  fi

# Бекапирование
  TIME_START=`date '+%Y-%m-%d %H:%M:%S'`
  UNIXTIME_START=`date "+%s"`

  echo ""                                                                                                                                           >> $BACKUP_LOG
  echo "---- START: $TIME_START ------------------------------------------------------------------------------------------------------------------" >> $BACKUP_LOG

  /usr/bin/mkdir -p  $BAC_DIR
  /usr/bin/tar -czf $BAC_DIR/etc_$NAME_DATE'_'$NAME_HOUR.tgz /etc/my.cnf.d /etc/my.cnf 2>/dev/null

# nice -n 10
  RESULT_BACKUP=$(innobackupex --user=$DB_USER --password=$DB_PASS --no-timestamp --no-version-check --parallel=8 --compress --compress-threads=4 $BAC_DIR 2>&1|tee -a $BACKUP_LOG|grep -v "prints \"completed OK!\"."|grep "completed OK!"|wc -l)
#  RESULT_BACKUP=$(innobackupex --user=$DB_USER --password=$DB_PASS --databases=mysql --no-timestamp --no-version-check --parallel=8 --compress --compress-threads=4 $BAC_DIR 2>&1|tee -a $BACKUP_LOG|grep -v "prints \"completed OK!\"."|grep "completed OK!"|wc -l)

  TIME_STOP=`date '+%Y-%m-%d %H:%M:%S'`
  UNIXTIME_STOP=`date "+%s"`
  let "LONG_BACKUP=$UNIXTIME_STOP-$UNIXTIME_START"
  BACKUP_SIZE=`du  -sb $BAC_DIR|awk {'print $1'}`
  BACKU_SIZE_H=`du -sh $BAC_DIR|awk {'print $1'}`
# Human-readable формат
  LONG_BACKUP_H=`printf '%dh:%dm:%ds\n' $(($LONG_BACKUP/3600)) $(($LONG_BACKUP%3600/60)) $(($LONG_BACKUP%60))`

  echo ""                                                                                                                                           >> $BACKUP_LOG
  echo "----  STOP: $TIME_STOP  ------------------------------------------------------------------------------------------------------------------" >> $BACKUP_LOG

# Текстовый отчет
  echo "---- START: $TIME_START ---------------------------"    >>$BACKUP_LOG_TXT
  echo "Backup status         : $RESULT_BACKUP"                 >>$BACKUP_LOG_TXT
  echo "Backup time           : $LONG_BACKUP_H"                 >>$BACKUP_LOG_TXT
  echo "Backup time in (sec)  : $LONG_BACKUP"                   >>$BACKUP_LOG_TXT
  echo "Backup size           : $BACKU_SIZE_H"                  >>$BACKUP_LOG_TXT
  echo "Backup size in (bytes): $BACKUP_SIZE"                   >>$BACKUP_LOG_TXT
  echo "----  STOP: $TIME_STOP ---------------------------"     >>$BACKUP_LOG_TXT
  echo ""                                                       >>$BACKUP_LOG_TXT
#
#  echo $TIME_START
#  echo $RESULT_BACKUP
#  echo $TIME_STOP
#  echo $LONG_BACKUP
#  echo $LONG_BACKUP_H
#  echo $BACKUP_LOG
#  echo $BAC_DIR
#  echo $BACKUP_SIZE
#  echo $BACKU_SIZE_H

# Вносим данные в БД
  SQL_REQUEST2="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE \
                (time_start_bk, time_stop_bk,    duration_bk,        size_bk,        status_bk,           mode_bk, location_bk) VALUES \
                ('$TIME_START', '$TIME_STOP', '$LONG_BACKUP', '$BACKUP_SIZE', '$RESULT_BACKUP', '$DB_BACKUP_MODE', '$BAC_DIR');"

  /usr/bin/mysql -D $DB_BACKUP_NAME -u$DB_USER -p$DB_PASS -e "$SQL_REQUEST2"

# Создание базы для внесения данных о резервном копировании
#
#SQL> CREATE DATABASE backup_db;
#SQL> USE backup_db;
#SQL> CREATE TABLE backup (id MEDIUMINT NOT NULL AUTO_INCREMENT Primary key, time_start_bk DATETIME, time_stop_bk DATETIME, duration_bk int(10), size_bk BIGINT(20), status_bk int(1), mode_bk VARCHAR(20), error_bk VARCHAR(200), location_bk VARCHAR(200));
#SQL> DESCRIBE backup;
