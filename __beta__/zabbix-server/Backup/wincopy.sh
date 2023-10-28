#!/bin/bash

# wincopy.sh - копирование файлов бэкапов на Win-шару для закатки на ленты

# --- Блок данных --------------------------------------------------
        NAME_HOME="/var/BACKUP/FULL_BACKUP"
	TARGET_FOLDER="/mnt/BACKUP_ZABBIX"
	TRIGGER_FILE="/mnt/BACKUP_ZABBIX/DO_NOT_DELETE.txt"
# Где хранить со статусами работы 
	DB_BACKUP_NAME=backup_db
	DB_BACKUP_TABLE=backup
	DB_BACKUP_MODE="TapeLibrary"
# Лимит свободного места на диске с бекапами, указывать в Гигабайтах
	FREE_LIMIT_IN_GB=877
# Путь к логам
	BACKUP_LOG=/var/log/mariadb/mariadb_backup_dev.log
	BACKUP_LOG_TXT=/var/log/mariadb/copy_txt_dev.log
# ------------------------------------------------------------------

NORMAL="$(echo -e '\033[0;39m')"
BLUE="$(echo -e '\033[1;34m')"
CYAN="$(echo -e '\033[1;36m')"
GREEN="$(echo -e '\033[1;32m')"
MAGENTA="$(echo -e '\033[1;35m')"
RED="$(echo -e '\033[1;31m')"
YELLOW="$(echo -e '\033[1;33m')"

STATUS_BK=0

# Проверка примонтирована ли шара 
if [ ! -f $TRIGGER_FILE ]; then
	 TIME_START=`date '+%Y-%m-%d %H:%M:%S'`                                                              ; \
	 QUERY="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE (time_start_bk, status_bk, mode_bk, error_bk) VALUES ('$TIME_START','$STATUS_BK','$DB_BACKUP_MODE','$TARGET_FOLDER not mounted');" ; \
	 mysql -D $DB_BACKUP_NAME -e "$QUERY"; \
	 echo ""                                                                           >>$BACKUP_LOG_TXT; \
	 echo "----------- $DIR_DATE ---------------------------"                          >>$BACKUP_LOG_TXT; \
	 echo "Backup status         : $RESULT_BACKUP"                                     >>$BACKUP_LOG_TXT; \
	 echo "Error                 : "$TARGET_FOLDER " not mounted" 					           >>$BACKUP_LOG_TXT; \
	 echo "-----------------------------------------------------------"                >>$BACKUP_LOG_TXT; \
	 echo $RED"ERROR!!! $TARGET_FOLDER not mounted "$NORMAL
	 exit 1
fi

# Проверка свободного места на шаре
FREE_MOUNT_SPACE=`df -k $TARGET_FOLDER | awk {'print $4'} | tail -n1`
let "FREE_LIMIT=$FREE_LIMIT_IN_GB*1024*1024"

if [ $FREE_MOUNT_SPACE -lt $FREE_LIMIT ]; then
	RESULT_BACKUP=0;
	TIME_START=`date '+%Y-%m-%d %H:%M:%S'`                                                              ; \
	QUERY="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE (time_start_bk, status_bk, mode_bk, error_bk) VALUES ('$TIME_START','$STATUS_BK','$DB_BACKUP_MODE','Free space is less than $FREE_LIMIT_IN_GB GiB');" ; \
	mysql -D $DB_BACKUP_NAME -e "$QUERY";
	echo $RED"ERROR!!! Free space is less than $FREE_LIMIT_IN_GB GiB "$NORMAL
	exit 1
fi

# Бекапирование
TIME_START=`date '+%Y-%m-%d %H:%M:%S'`
UNIXTIME_START=`date "+%s"`

echo ""                                                                                                                                           >> $BACKUP_LOG
echo "---- START: $TIME_START ------------------------------------------------------------------------------------------------------------------" >> $BACKUP_LOG
ERRORS=$(rsync -azrh --stats $NAME_HOME $TARGET_FOLDER 2>&1|tee -a $BACKUP_LOG| grep "rsync:"| grep "failed")
RESULT_BACKUP=$(echo "$ERRORS" | grep -v ^$ | wc -l)
if [ "$RESULT_BACKUP" -eq "0" ]; then 
	STATUS_BK=1
fi

TIME_STOP=`date '+%Y-%m-%d %H:%M:%S'`
UNIXTIME_STOP=`date "+%s"`
let "LONG_BACKUP=$UNIXTIME_STOP-$UNIXTIME_START"

LONG_BACKUP_H=`printf '%dh:%dm:%ds\n' $(($LONG_BACKUP/3600)) $(($LONG_BACKUP%3600/60)) $(($LONG_BACKUP%60))`

echo ""                                                                                                                                           >> $BACKUP_LOG
echo "----  STOP: $TIME_STOP  ------------------------------------------------------------------------------------------------------------------" >> $BACKUP_LOG

# Текстовый отчет
echo "---- START: $TIME_START ---------------------------"    >>$BACKUP_LOG_TXT
echo "Backup status         : $RESULT_BACKUP"                 >>$BACKUP_LOG_TXT
echo "Backup time           : $LONG_BACKUP_H"                 >>$BACKUP_LOG_TXT
echo "Backup time in (sec)  : $LONG_BACKUP"                   >>$BACKUP_LOG_TXT
echo "----  STOP: $TIME_STOP ---------------------------"     >>$BACKUP_LOG_TXT
echo ""                                                       >>$BACKUP_LOG_TXT

# Вносим отчет о копировании в БД для Zabbix
QUERY="USE $DB_BACKUP_NAME; INSERT INTO $DB_BACKUP_TABLE \
								(time_start_bk, time_stop_bk,    duration_bk,              status_bk,           mode_bk, error_bk) VALUES \
								('$TIME_START', '$TIME_STOP', '$LONG_BACKUP', '$STATUS_BK', '$DB_BACKUP_MODE', '$ERRORS');"

mysql -D $DB_BACKUP_NAME -e "$QUERY"

if [ "$STATUS_BK" -eq "0" ]; then 
		echo $RED"ERROR!!! Errors occurred while copying: $ERRORS "$NORMAL
		exit 1
fi

#Удаляем пустые папки 
# find $TARGET_FOLDER -type d -empty -exec rmdir {} \;

echo $GREEN"OK!!!"$NORMAL && exit 0

# Создание базы для внесения данных о резервном копировании
#
#SQL> CREATE DATABASE backup_db;
#SQL> USE backup_db;
#SQL> CREATE TABLE backup (id MEDIUMINT NOT NULL AUTO_INCREMENT Primary key, time_start_bk DATETIME, time_stop_bk DATETIME, duration_bk int(10), size_bk BIGINT(20), status_bk int(1), mode_bk VARCHAR(20), error_bk VARCHAR(200), location_bk VARCHAR(200));
#SQL> DESCRIBE backup;
