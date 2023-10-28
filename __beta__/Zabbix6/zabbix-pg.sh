#!/bin/bash

#ansible-playbook -i hosts_prod pg.yml

#ansible-playbook -i hosts_prod pg.yml --tags reconfigure

# For reconfigure   PostgreSQL node 2 (slave)
ansible-playbook -i hosts_prod pg.yml --tags reconfigure
