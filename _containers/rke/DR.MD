# DR план K8S

Проверить работоспособность кластера:
```
bash s2._status_nodes.sh
```

Все ноды должны быть в статусе Ready.

Запустить деинсталляцию кластера StorePlusProdRes3:
```
bash s9._clean_all_.sh
```

Запустить разворачивание кластера StorePlusProdRes3:
```
bash s1._rebuild_cluster_.sh
```

Разворачиваем Rancher UI:
```
bash s3._deploy_rancher_only_custom_.sh
```

Восстановить роли пользователей:
```
bash s5._restore_users_.sh
```

Проверка статуса:
```
bash s6._status_pods_.sh
```

---
