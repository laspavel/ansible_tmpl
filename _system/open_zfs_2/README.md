# Установка поддержки ZFS.(Со сборкой пакетов из исходных кодов)

# Требования:
    * Debian 12
    * Oracle Linux 8, Oracle Linux 9
    * Установленный Docker (Для сборки rpm & deb пакетов)

# Установка
1) Параметры роли:
    * zfs_version - версия устанавливаемого пакета (По умолчанию, 2.3.0)
2) Запуск: 

Подготовка необходимых пакетов:
```
./zfs_build_deb12.sh 2.3.0
./zfs_build_rpm8.sh 2.3.0
./zfs_build_rpm9.sh 2.3.0
```
После подготовки в папках:

* roles/open_zfs_2/files/deb12
* roles/open_zfs_2/files/rpm8
* roles/open_zfs_2/files/rpm9

будут необходиые бинари для деплоя.

```
ansible-playbook -i hosts zfs_deploy_2.yml
```

# Основные команды

## Подключение ZFS

Создаёт пул ZFS с именем zdata, используя устройства /dev/sda и /dev/sdb.
> zpool create zdata /dev/sda /dev/sdb

Создаёт файловую систему test в пуле zdata.
> zfs create zdata/test

Устанавливает точку монтирования для файловой системы.
> zfs set mountpoint=/ZFS zdata/test

Монтирует все файловые системы ZFS, у которых указаны точки монтирования.:
> zfs mount -a

## Мониторинг ZFS
Показывает статус всех пулов ZFS, включая их состояние (ONLINE, DEGRADED, и т. д.) и любые ошибки.
> zpool status

Отображает список пулов с информацией о размере, использованном пространстве и доступном месте.
> zpool list

Показывает список файловых систем ZFS и их свойства (размер, точка монтирования и т. д.).
> zfs list

Показывает статистику ввода/вывода для пула zdata.
> zpool iostat -v zdata

Мониторинг с помощью zabbix: https://github.com/Cosium/zabbix_zfs-on-linux/

## Восстановление после сбоя

Идентифицирует, есть ли сбойные устройства или другие проблемы.
> zpool status

Заменяет сбойное устройство /dev/sda на новое /dev/sdc
> zpool replace zdata /dev/sda /dev/sdc

Удаляет ошибки из журнала ошибок пула.
> zpool clear zdata

Выполняет проверку целостности данных и исправляет ошибки, если это возможно.
> zpool scrub zdata

Показывает прогресс проверки (scrub).
> zpool status

## Отключение ZFS

Размонтирует указанную файловую систему.
> zfs umount zdata/test

Экспортирует пул для безопасного отключения или перемещения.
> zpool export zdata

Импортировать пул (при повторном подключении)
> zpool import zdata


## Дополнительно

Включение сжатие lz4 для указанной файловой системы.
> zfs set compress=lz4 zdata/test

Включение дедупликации для указанной файловой системы.
> zfs set dedup=on zdata/test

Показывает статистику дедупликации для указанного пула.
> zdb -S zdata

## Рекомендуемый порядок действий

* Подключить и настроить пул с помощью zpool create.
* Создать файловую систему ZFS и задать точку монтирования.
* Мониторить статус пула с помощью zpool status и zpool list.
* При сбое использовать команды замены устройств и проверки целостности.
* При отключении пула сначала размонтировать файловую систему, затем экспортировать пул.


---
https://github.com/openzfs/zfs
https://github.com/openzfs/zfs/discussions/14977
https://openzfs.github.io/openzfs-docs/Developer%20Resources/Custom%20Packages.html