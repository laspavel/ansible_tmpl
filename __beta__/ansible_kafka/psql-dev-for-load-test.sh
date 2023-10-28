#!/bin/bash

# SH-DB-MAIN-D04 (postgreSQL 12 для нагрузочного тестирования)

# For first install PostgreSQL 12 and filebeat & metricbeat

#ansible-playbook -i hosts-dev pg_for_load_test.yml -e "ROLE=pg_standalone" --tags reconfigure
#ansible-playbook -i hosts-dev pg_for_load_test.yml -e "ROLE=pg_filebeat"
ansible-playbook -i hosts-dev pg_for_load_test.yml -e "ROLE=pg_metricbeat"


# For reconfigure   PostgreSQL 12

#ansible-playbook -i hosts-dev pg_for_load_test.yml --tags reconfigure
#ansible-playbook -i hosts-dev pg_for_load_test.yml -e "ROLE=pg_standalone" --tags reconfigure
