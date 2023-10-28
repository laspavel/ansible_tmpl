# Коллекция Ansible плейбуков для каждодневной работы

#### Пример запуска:
`ansible-playbook -i inventory.ini sshkeycopy.yml --ask-pass`

`ansible-playbook -i inventory.ini base.yml`

`ansible-playbook -l k8s-spray sshkeycopy.yml --ask-pass`

    -l 'SUBSET', --limit 'SUBSET'
          further limit selected hosts to an additional pattern
      
    В нашем случае "-l k8s-spray" означает брать данные о хостах из файла (по умолчанию) /etc/ansible/hosts - группа k8s-spray.

#### Список плейбуков:
* sshkeycopy.yml - подключение ключей ко всем хостам
* base.yml - Подключение EPEL установка базового софта
* disable_firewall_and_swap.yml - Отключение FirewallD и SWAP раздела (Для K8S)
* add_host_and_selinux_conf.yml  - добавление в каждый обрабатываемый хост в /etc/hosts каждой ноды inventory. Переключение SeLinux в permissive
* add_host_and_selinux_disable.yml - - добавление в каждый обрабатываемый хост в /etc/hosts каждой ноды inventory. Переключение SeLinux в disabled
* zabbix-agent.yml - Деплой Zabbix Agent на хостовых машинах
* sshkeydel.yml - yдаление ключей SSH созданных на хостах ранее.

#### Ссылки:

Ansible – Краткое руководство
https://coderlessons.com/tutorials/noveishie-tekhnologii/vyuchit-ansible/ansible-kratkoe-rukovodstvo
