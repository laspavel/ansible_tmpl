#!/bin/bash

# For first install PostgreSQL 12
#ansible-playbook -i hosts-dev pg_kafka_connect.yml
ansible-playbook -i hosts-dev pg_kafka_connect.yml -e "ROLE=pg_kafka_connect"
ansible-playbook -i hosts-dev pg_kafka_connect.yml -e "ROLE=pg_filebeat"
ansible-playbook -i hosts-dev pg_kafka_connect.yml -e "ROLE=pg_metricbeat"

# For reconfigure   PostgreSQL 12
#ansible-playbook -i hosts-dev pg_kafka_connect.yml --tags reconfigure
#ansible-playbook -i hosts-dev pg_kafka_connect.yml -e "ROLE=pg_kafka_connect" --tags reconfigure
