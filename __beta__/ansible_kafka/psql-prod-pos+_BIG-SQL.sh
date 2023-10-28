#!/bin/bash

# For first install PostgreSQL 12
#ansible-playbook -i hosts-prod-pos+ pg_big.yml

# For reconfigure   PostgreSQL 12
ansible-playbook -i hosts-prod-pos+ pg_big.yml --tags reconfigure

# For reconfigure   PostgreSQL 12 node 2 (slave)
#ansible-playbook -i hosts-prod-pos+ pg_big.yml --tags reconfigure --limit pg_big[0]

# Add metricbeat & filebeat
#ansible-playbook -i hosts-prod-pos+ pg_big_metricbeat.yml
#ansible-playbook -i hosts-prod-pos+ pg_big_filebeat.yml
