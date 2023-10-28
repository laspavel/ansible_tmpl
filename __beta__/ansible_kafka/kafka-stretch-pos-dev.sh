#!/bin/bash

# For first install Kafka Stretch.yml
#ansible-playbook -i hosts-pos-dev kafka_stretch.yml
# For reconfigure   Kafka
#ansible-playbook -i hosts-pos-dev kafka_stretch.yml --tags reconfigure

# For reconfigure   Kafka on node 3 (0,1,2)
#ansible-playbook -i hosts-pos-dev kafka_stretch.yml --tags reconfigure --limit kafka[2]
#ansible-playbook -i hosts-pos-dev kafka_stretch.yml --tags reconfigure,restart --limit kafka[0]
#ansible-playbook -i hosts-pos-dev kafka_stretch.yml --tags restart --limit kafka[0]

# For STATUS Kafka cluster
#ansible-playbook -i hosts-pos-dev kafka_stretch.yml --tags status

# For RESTART Kafka cluster
#ansible-playbook -i hosts-pos-dev kafka_stretch.yml --tags restart

# Metricbeat & filebeat
#ansible-playbook -i hosts-pos-dev kafka_metricbeat.yml
#ansible-playbook -i hosts-pos-dev kafka_filebeat.yml

# DNS Change
#ansible-playbook -i hosts-pos-dev edit_dns.yml --extra-vars "variable_host=pg"



# Для смены времени хранения топика - указать имя топика и время хранения в мс retention.ms=86400000 (86400000 - 24 часа)
# /home/kafka/kafka/bin/kafka-configs.sh --bootstrap-server 127.0.0.1:9092 --entity-type topics --entity-name healthchecks-topics --alter --add-config retention.ms=86400000
#







# ========= ARCHIVE =====================

# For first install Kafka
#ansible-playbook -i hosts-pos-dev kafka_cluster.yml
# For reconfigure   Kafka
#ansible-playbook -i hosts-pos-dev kafka_cluster.yml --tags reconfigure

# For reconfigure   Kafka on node 3 (0,1,2)
#ansible-playbook -i hosts-pos-dev kafka_cluster.yml --tags reconfigure --limit kafka[2]
#ansible-playbook -i hosts-pos-dev kafka_cluster.yml --tags reconfigure,restart --limit kafka[0]
#ansible-playbook -i hosts-pos-dev kafka_cluster.yml --tags restart --limit kafka[0]

# Metricbeat & filebeat
#ansible-playbook -i hosts-pos-dev kafka_metricbeat.yml
#ansible-playbook -i hosts-pos-dev kafka_filebeat.yml

# DNS Change
#ansible-playbook -i hosts-pos-dev edit_dns.yml --extra-vars "variable_host=pg"



# Для смены времени хранения топика - указать имя топика и время хранения в мс retention.ms=86400000 (86400000 - 24 часа)
# /home/kafka/kafka/bin/kafka-configs.sh --bootstrap-server 127.0.0.1:9092 --entity-type topics --entity-name healthchecks-topics --alter --add-config retention.ms=86400000
#
