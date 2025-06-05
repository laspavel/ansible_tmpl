#!/bin/bash

GROUP="LPA_UPDATE_D12"

# ansible $GROUP -i hosts -u root -m ansible.builtin.shell -a "systemctl stop ir_agent.service"
ansible-playbook -i hosts start_updateos.yml --tags=local_security --extra-vars "variable_host=$GROUP"
