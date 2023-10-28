#!/bin/bash

# =============================================
# Don't USE we have a global Kafka Cluster !!!!
# =============================================





# For first install Kafka
#ansible-playbook -i hosts-res kafka_cluster.yml

# For reconfigure   Kafka
#ansible-playbook -i hosts-res kafka_cluster.yml --tags reconfigure

# For reconfigure   Kafka on node 3 (0,1,2)
#ansible-playbook -i hosts-res kafka_cluster.yml --tags reconfigure --limit kafka[2]
#ansible-playbook -i hosts-res kafka_cluster.yml --tags reconfigure
#ansible-playbook -i hosts-res kafka_cluster.yml --tags restart --limit kafka[0]

# For install Metricbeat & filebeat
#ansible-playbook -i hosts-res kafka_metricbeat.yml
#ansible-playbook -i hosts-res kafka_filebeat.yml
