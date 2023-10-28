#!/bin/bash

#ansible-playbook -i hosts_dev install.yml
#ansible-playbook -i hosts_dev pg.yml

ansible-playbook -i hosts_dev zabbix.yml
