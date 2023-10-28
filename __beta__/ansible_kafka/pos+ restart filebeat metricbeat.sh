#!/bin/bash

ansible -i hosts-prod-pos+ -a 'systemctl restart metricbeat' kafka_stretch
ansible -i hosts-prod-pos+ -a 'systemctl restart filebeat' kafka_stretch

ansible -i hosts-prod-pos+ -a 'systemctl restart metricbeat' pg
ansible -i hosts-prod-pos+ -a 'systemctl restart filebeat' pg

ansible -i hosts-prod-pos+ -a 'systemctl restart metricbeat' pg_big
ansible -i hosts-prod-pos+ -a 'systemctl restart filebeat' pg_big
