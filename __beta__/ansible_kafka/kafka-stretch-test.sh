#!/bin/bash

#
# Развёртывание кластера с нуля (когда нет данных)
#

# For first install Kafka
#ansible-playbook -i hosts-test kafka_stretch.yml

# Clean Data Center 2 (DC2)
#ansible-playbook -i hosts-test kafka_stretch.yml --tags clean --limit kafka_dc2

# For reconfigure   Kafka
#ansible-playbook -i hosts-test kafka_stretch.yml --tags reconfigure

# For reconfigure   Kafka on node 3 (0,1,2)
#ansible-playbook -i hosts-test kafka_stretch.yml --tags reconfigure --limit kafka[2]
#ansible-playbook -i hosts-test kafka_stretch.yml --tags reconfigure
#ansible-playbook -i hosts-test kafka_stretch.yml --tags restart --limit kafka[0]

# For install Metricbeat & filebeat
#ansible-playbook -i hosts-test kafka_metricbeat.yml
#ansible-playbook -i hosts-test kafka_filebeat.yml

#
# Проблема в Днепровском ДЦ
#

# 1. Назначаем основным датацентром - Киев (DC2)
#ansible-playbook -i hosts-test kafka_stretch.yml -e master_dc=kafka_dc2 --limit kafka_dc2

# После возврата ДЦ Днепр в строй, Киевский ДЦ - основной (имеет больший вес)
# 2. Делаем основным датацентром Киев (DC2) для Днепра (DC1) [после сценария падения Днепра]
#ansible-playbook -i hosts-test kafka_stretch.yml -e master_dc=kafka_dc2 --limit kafka_dc1

# 3. Назначаем всем ДЦ (Киев Днепр) одинаковый вес (выгдялит как первоначальная установка)
#ansible-playbook -i hosts-test kafka_stretch.yml

#
# Расширение до 6 нод кластера (Днепр - Киев), имеем 3 ноды в Днепре (DC1)
#

# 1. Очищаем Киевские ноды (DC2)
#ansible-playbook -i hosts-test kafka_stretch.yml --tags clean --limit kafka_dc2

# 2. Запсскаем развёртывание кластера
ansible-playbook -i hosts-test kafka_stretch.yml

# 3. Установить фактор репликации равный кол-ку нод в кластере (обычно 2-а датацентра)
# Выполнить, на любой ноде, скрипт - /home/kafka/scripts/change_replication_factor_for_all_topics.sh
# Может длиться до 30 минут, работать с кластером уже можно


#
# Бекапирование
#

# 2. Установить фактор репликации равный кол-ку нод в датацентре (кластере)
# Выполнить, на любой ноде, скрипт - /home/kafka/scripts/change_replication_factor_for_all_topics.sh
