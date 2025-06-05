#!/bin/bash

GROUP="LPA_UPDATE_D5"
INVENTORY="hosts"
USER="root"

# Получаем список хостов в группе
hosts=$(ansible $GROUP -i $INVENTORY --list-hosts | tail -n +2)

for host in $hosts; do
    echo "Ребутим хост $host"
    
    # Ребутим текущий хост с использованием модуля reboot
    ansible $host -i $INVENTORY -u $USER -m ansible.builtin.reboot

    echo "Ожидание, пока узлы не станут Ready"
    
    # Ждем, пока все узлы станут Ready
    while true; do
        sleep 5
        not_ready_count=$(kubectl get nodes | grep "NotReady" | wc -l)
        if [ "$not_ready_count" -eq 0 ]; then
            echo "Все узлы в статусе Ready. Переходим к следующему хосту."
            sleep 15
            break
        else
            echo "Ожидание... Узлов NotReady: $not_ready_count"
        fi
    done

    echo "Хост $host успешно перезагружен и все узлы в статусе Ready."
done

echo "Процесс завершен."
