# Разворачивание VELERO

1) Скопировать inventory в папку плейбука с плейбука разворачивания кластера
2) Добавить в необходимые параметры:

- docker_user - имя основного пользователя на бастион-хосте

- velero_ver - версия устанавливаемого ПО (Например "v1.5.2")

- aws_access_key_id и aws_secret_access_key - ключи для доступа к S3 хранилищу (Minio)

- velero_config - месторасположение файла конфига Velero

- velero_ttl - время жизни бэкапов (Например, "168h0m0s")

- velero_schedule - расписание запуска в cron-формате (Например, "0 * * * *")

- velero_taskname - имя задачи (Например "backup")

- s3Url - URL S3 хранилища (Например, "http://minio-test.atbmarket.com:9000" или "http://172.16.73.132:9000"

- bucket - имя бакета для резервирования (Например, "velero-prod-kiev")

- kube_config - имя файла конфигурации K8S 


По-умолчанию при разворачивании будут использоваться параметры из папки /roles/velero/default/main.yml

# Разворачиваем MINIO. 
Воспользоваться можно готовым манифестом из папки _minio

* Настроить env (Как образец можно взять файл .env.example):
    HOMEVOLUME- распроржение статичной папки (volume)
    ACCESS_KEY и SECRET_KEY - ключи для доступа к S3 хранилищу
    S3URL - URL S3 хранилища.

* docker-compose up -d

4) ansible-playbook -i inventory/site deploy_velero.yml

### Добавление доугого бакета MINIO:
velero backup-location create prod1 --access-mode ReadOnly --bucket backup-k8s-prod --provider=aws --config region=minio,s3ForcePathStyle="true",s3Url=http://minio.atbmarket.com:9000

Где:
prod1 - имя локации
ReadOnly - режим доступа (м.б. ReadOnly или ReadWrite)
backup-k8s-prod - имя бакета который должен быть подключен

Все что после --сonfig дополнительные параметры подключения 