#!/bin/bash

# For first install Kafka
#ansible-playbook -i hosts-prod kafka_cluster.yml
# For reconfigure   Kafka
#ansible-playbook -i hosts-prod kafka_cluster.yml --tags reconfigure

# For reconfigure   Kafka on node 3 (0,1,2)
ansible-playbook -i hosts-prod kafka_cluster.yml --tags reconfigure --limit kafka[0]
#ansible-playbook -i hosts-prod kafka_cluster.yml --tags reconfigure
#ansible-playbook -i hosts-prod kafka_cluster.yml --tags restart --limit kafka[2]

# Metricbeat & filebeat
#ansible-playbook -i hosts-prod kafka_metricbeat.yml
#ansible-playbook -i hosts-prod kafka_filebeat.yml
