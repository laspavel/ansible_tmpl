#!/bin/bash

python3.6 cmdb2ansible.py

GROUP="TI5"
ansible-playbook -i inventory.ini dns_report.yml --extra-vars "variable_host=$GROUP"
#ansible-playbook -i inventory.ini ping.yml --extra-vars "variable_host=$GROUP"
#ansible-playbook -i inventory.ini 1.DNS_change.yml --ask-pass --extra-vars "variable_host=$GROUP"
