# Ansible Role for install WAP

## Разворачивание:

* inventory.ini - список серверов для применения плейбука
* vars/main.yml - параметры плейбука

## Конфигурирование:

В папку files (roles/nginx-wap/files):
* keys - ложим ключи для деплоя
* conf - ложим конфиги для деплоя (*.conf - для включенные, *.off - выключенные).

## Запуск:

`ansible-playbook -i inventory.ini WAPDeploy.yml`

или

`WAPDeploy.sh`

## Бэкапы: 

Бэкапы трех последних разворачиваний лежат на целевых ВМ в папке /root/nginx_backup:
* wap - ssl сертификаты. Для отката нужно эту папку положить в /etc/ssl предварительно удалив /etc/ssl/wap
* nginx - папка с конфигами nginx. Положить нужно в /etc предварительно удалив /etc/nginx