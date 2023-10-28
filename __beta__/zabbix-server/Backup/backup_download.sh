#!/bin/bash

  mkdir /var/BACKUP/FULL_BACKUP
  DATE=`date '+%Y-%m-%d %H-%M-%S'`

  echo ""                                        >> /var/log/rsync.log
  echo "---- $DATE --------------"               >> /var/log/rsync.log
  echo ""                                        >> /var/log/rsync.log

#  rsync -uvrogth --progress --delete-after --password-file=/etc/rsyncd.scrt  backup@172.16.74.35::full_backups   /var/BACKUP/FULL_BACKUP   >> /var/log/rsync.log
#  rsync -uvrogth --progress --delete-after --password-file=/etc/rsyncd.scrt  backup@172.16.74.35::config_backups /var/BACKUP/CONFIG_BACKUP >> /var/log/rsync.log
  rsync -uvrogth --progress --delete-before --password-file=/etc/rsyncd.scrt  backup@172.16.74.35::full_backups   /var/BACKUP/FULL_BACKUP   >> /var/log/rsync.log
  rsync -uvrogth --progress --delete-before --password-file=/etc/rsyncd.scrt  backup@172.16.74.35::config_backups /var/BACKUP/CONFIG_BACKUP >> /var/log/rsync.log

  echo ""                                        >> /var/log/rsync.log
  echo "---------------------------------------" >> /var/log/rsync.log
  echo ""                                        >> /var/log/rsync.log

#
# -u, --update                пропускать обновление файлов, которые новее исходных
# -v, --verbose               становится более подробным/пиздливым (увеличение отладочной информации)
# -r, --recursive             рекурсия в директориях (всё что в директориях тоже схавает)
# -o, --owner                 сохранить владельца (только под root)
# -g, --group                 сохранить группу
# -t, --times                 сохранить дату изменения
# -h, --human-readable        вывод цифр в читаемом виде (Кб, Мб, Гб)
# -t, --times                 сохранить дату изменения

# -l, --links                 copy symlinks as symlinks
# -p, --perms                 сохранить права доступа
#
