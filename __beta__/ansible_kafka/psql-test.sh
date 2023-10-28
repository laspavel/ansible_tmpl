#!/bin/bash

# For first install PostgreSQL 12
#ansible-playbook -i hosts-test pg.yml

# For reconfigure   PostgreSQL 12
ansible-playbook -i hosts-test pg.yml --tags reconfigure

# For reconfigure   PostgreSQL 12 node 2 (slave)
#ansible-playbook -i hosts-test pg.yml --tags reconfigure --limit pg[1]
