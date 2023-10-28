#!/bin/bash

# For first install PostgreSQL 14
ansible-playbook -i hosts pg.yml

# For reconfigure   PostgreSQL 14
#ansible-playbook -i hosts pg.yml --tags reconfigure

# For reconfigure   PostgreSQL 14 node 2 (slave)
#ansible-playbook -i hosts pg.yml --tags reconfigure --limit pg[1]
