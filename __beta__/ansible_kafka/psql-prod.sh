#!/bin/bash

# For first install PostgreSQL 12
#ansible-playbook -i hosts-prod pg.yml

# For reconfigure   PostgreSQL 12
#ansible-playbook -i hosts-prod pg.yml --tags reconfigure

# For reconfigure   PostgreSQL 12 node 2 (slave)
#ansible-playbook -i hosts-prod pg.yml --tags reconfigure --limit pg[1]

# Add metricbeat & filebeat
ansible-playbook -i hosts-prod pg_metricbeat.yml
ansible-playbook -i hosts-prod pg_filebeat.yml
