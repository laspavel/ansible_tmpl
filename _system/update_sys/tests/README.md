# Обновление хостов

## Подготовка

1) Должен быть актуальный hosts (файл с хостами который будет использоваться при обработке)
2) В скриптах s00,s01,s02,s03,s04,s05,s10,s11 должна быть задана группа хостов для обработки (параметр GROUP) из hosts (Например UPDATE_T1,prepare-gr,SU_0355_02).

## Процесс 
1) Копирование файла с описанием репозитория на удаленные хосты. (На нем по-умолчанию он выключен). 
Делается разово при первом обновлении.

```
bash s00.copy_filerepo.sh
```

2) Выключение службы Rapid7 (С выключенной службой процесс перезагрузки ВМ происходит заничельно быстрее. Простой минимален).

```
bash s01.rapid7_stop.sh
```

3)Обновление 

3a) Запуск процесса Security обновления с локального зеркала

```
bash s02.start_Local_Security.sh
```

3b) Запуск процесса Security обновления с глобального зеркала (С Интернет)
```
bash s03.start_Security.sh
```

3c) Запуск процесса Full обновления с локального зеркала
```
bash s04.start_Local_Update.sh
```

3d) Запуск процесса Full обновления с глобального зеркала (С Интернет)
```
bash s05.start_Update.sh
```

4) Перезагрузка.

4a) Для ВМ которые не являются K8S кластерами:

```
bash s10.reboot.sh
```

Для хостов которые являются нодами K8S кластеров:

```
// переключаемся в нужный контекст (На примере StorePlusDev3)
kx StorePlusDev3
bash s11.reboot_k8s_nodes.sh
```

5) Обновление статистики. Обновляется report/report3.xlsx (Формирует новые из CMDB и подсчитывает статус обновленных хостов)

```
bash s99.report3.sh
```

ВАЖНО: При формировании статистики файл НЕ ДОЛЖЕН БЫТЬ КЕМ-ТО ОТКРЫТ.

## Дополнения

1) Скрипт обновления конкретных пакетов. (Аналогия yum update <Пакеты>). Требуемые зависимости подтянутся автоматически.

Пример запуска

```
bash d1.start_update_packages.sh openssl,openssh,nss 
```

2) Установка обновления через shell. Использовать есть штатный модуль ansible не отработал. СКРИПТ НЕ ПРЕРЫВАТЬ !!!
```
d2.yum_update_Security.sh
```

# Установка обновлений с локального зеркала вручную:

OL7:
```
yum update --security --disablerepo="*" --enablerepo=local_ol7_latest --enablerepo=local_ol7_UEKR5 --enablerepo=local_ol7_UEKR6 --enablerepo=local_ol7_EPEL
```

OL8:
```
yum update --security --disablerepo="*" --enablerepo=local_ol8_baseos_latest --enablerepo=local_ol8_appstream --enablerepo=local_ol8_UEKR7 --enablerepo=local_ol8_EPEL --enablerepo=local_ol8_EPEL_modular
```