#!/bin/bash

# For first install PostgreSQL 12
ansible-playbook -i hosts-test pg_zabbix.yml -e "ROLE=pg_standalone"

# For reconfigure   PostgreSQL 12
#ansible-playbook -i hosts-test pg_zabbix.yml --tags reconfigure
#ansible-playbook -i hosts-test pg_zabbix.yml -e "ROLE=pg_standalone" --tags reconfigure
