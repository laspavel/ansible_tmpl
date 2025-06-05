[ ] Разобраться нужно ли делать шифрование секретов. На что может повлиять ?

rke2 secrets-encrypt enable
rke2 secrets-encrypt status
rke2 secrets-encrypt rotate

[X] Добавить функционал деплоя Rancher UI как из репозитория так кастомным чартом
[X] Подготовка Bastion машины (Установка инструментов и конфигурации). Сделать отдельной ролью как сейчас.Версии инструментов нужно зафиксировать.
[?] Применение необходимых патчей K8S Post-установочные действия. (calico-controllers, metric-servers - пока есть проблемы)
[ ] Восстановление и Бэкапирование профилей и шаблонов ролей.
[X] Быстрое разваливание кластера 
[ ] Траблшутинг (В случае если кластер не собирается)
    ??? Выхлоп логов в случае ошибки.(rke2_debug=true ?)
[ ] Пересмотреть все роли на предмет лишних действий которые уже неактуальны


[ ] ТЕСТЫ


[X] Подготовка ноды (prepare)
[X] Сборка кластера (new-cluster, cluster)
[X] Добавление новых мастер нод (add-node)
[X] Добавление воркер нод (add-node)
[X] Удаление воркер код (remove-node)
[X] Удаление мастер нод (remove-node)
[X] Реконфигурирование (rebuild)
[X] Применение патчей.и доп.настроек (patch)
[X] Откат патчей и доп.настроек 
[X] Установка Rancher UI c репозитория (deploy_rancher)
[x] Установка кастомного Rancher UI (deploy_rancher)
[x] Удаление Rancher UI (uninstall_racnher)
[X] Конфигурирование бастион ВМ  (bastion)
[X] Сохранение профилей (backup_users)
[X] Восстановление профилей  (restore_users)_
[X] Установка Velero (deploy_velero) 
[X] Удаление Velero (remove_velero) 


[ ] Документация и траблшутинг (Логирование)

[ ] Rancher native backup and restore - https://ranchermanager.docs.rancher.com/how-to-guides/new-user-guides/backup-restore-and-disaster-recovery