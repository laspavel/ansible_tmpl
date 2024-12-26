# Настройка

1.Конфигурация Master-сервера

Добавьте в /etc/my.cnf:

```ini
[mysqld]
server-id=1
binlog_format=ROW
```

Перезапустите сервер:

```bash
systemctl restart mysql
```

Создайте пользователя для репликации:
```sql
CREATE USER 'replication_user'@'%' IDENTIFIED WITH mysql_native_password BY 'your_password';
GRANT REPLICATION SLAVE ON *.* TO 'replication_user'@'%';
FLUSH PRIVILEGES;
```

Создание и подготовка резервной копии:
```
mkdir -p /backup/xtrabackup
chown mysql:mysql /backup/xtrabackup
xtrabackup --backup --target-dir=/backup/xtrabackup --user=root --password=your_password
xtrabackup --prepare --target-dir=/backup/xtrabackup
```

Получите позицию бинарного лога для настройки Slave:
```bash
cat /backup/xtrabackup/xtrabackup_binlog_info

#На выходе:
#
#binlog.000001 12345
#
#File (binlog.000001) и Position (12345)
```

Проверьте работу Master (бинарные логи должны записыватся):
```bash
ls -lh /var/lib/mysql/
```

2. Конфигурация Slave-сервера

Добавьте в /etc/my.cnf:
```ini
[mysqld]
server-id=2
read_only=ON
super_read_only=ON
```

Перезапустите сервер:
```bash
systemctl restart mysql
```

Перенесите резервную копию на Slave:
```bash
mkdir -p /backup/xtrabackup
scp -r master_ip:/backup/xtrabackup/* /backup/xtrabackup
```

Восстановите данные на Slave:
```bash
systemctl stop mysql
rm -rf /var/lib/mysql/*
xtrabackup --copy-back --target-dir=/backup/xtrabackup
chown -R mysql:mysql /var/lib/mysql
systemctl start mysql
```

Настройка и запуск репликации:
```sql
CHANGE MASTER TO
    MASTER_HOST='Master_IP',
    MASTER_USER='replication_user',
    MASTER_PASSWORD='your_password',
    MASTER_LOG_FILE='binlog.000001',
    MASTER_LOG_POS=12345;
START SLAVE;
```

Проверьте состояние репликации:
```
SHOW SLAVE STATUS\G;
```

# Проверка работы:
Master выполните:
```sql
CREATE DATABASE test_db;
USE test_db;
CREATE TABLE test_table (id INT PRIMARY KEY, value VARCHAR(50));
INSERT INTO test_table VALUES (1, 'Hello'), (2, 'World');
```

На Slave выполните:
```sql
SELECT * FROM test_db.test_table;
```

# Переключение с Master на Slave (Failover или Planned Switch)

Проверьте статус репликации на текущем Slave (который станет новым Master):

```sql
SHOW SLAVE STATUS\G;
```

Убедитесь, что сервер синхронизирован:
* Seconds_Behind_Master = 0 (репликация догнала Master).
* Slave_IO_Running = Yes и Slave_SQL_Running = Yes.
Если есть отставание, подождите, пока Slave синхронизируется с Master.

Остановите записи на текущем Master:
```sql
FLUSH TABLES WITH READ LOCK;
SET GLOBAL read_only = 1;
```

Остановите репликацию на Slave:
```sql
STOP SLAVE;
RESET SLAVE ALL;
```

Переключите приложения на новый Master

Сделайте новый Master доступным для записи.

На новом Master (бывшем Slave):
```
SET GLOBAL read_only = 0;
```

Настройте репликацию для нового Slave

На новом Master получаем FIle and Position:
```sql
SHOW MASTER STATUS;
```

На старом Master (который станет новым Slave) настройте репликацию, чтобы он подключился к новому Master:
```sql
CHANGE MASTER TO
    MASTER_HOST='New_Master_IP',
    MASTER_USER='replication_user',
    MASTER_PASSWORD='your_password',
    MASTER_LOG_FILE='binlog.000001',  -- Значение File из SHOW MASTER STATUS
    MASTER_LOG_POS=12345; -- Значение Position из SHOW MASTER STATUS
START SLAVE;
```










