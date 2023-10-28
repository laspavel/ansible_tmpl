#!/bin/bash

# For first install PostgreSQL 12
#ansible-playbook -i hosts-dev pg.yml

# For reconfigure   PostgreSQL 12
ansible-playbook -i hosts-dev pg.yml --tags reconfigure

# Add metricbeat & filebeat
#ansible-playbook -i hosts-dev pg_metricbeat.yml
#ansible-playbook -i hosts-dev pg_filebeat.yml
