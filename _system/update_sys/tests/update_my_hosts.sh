#!/bin/bash

GROUP="all"
hosts=$1
ansible-playbook -i $hosts start_updateos.yml --tags=repocopy --extra-vars "variable_host=$GROUP"
ansible $GROUP -i $hosts -u root -m ansible.builtin.shell -a "systemctl stop ir_agent.service"
