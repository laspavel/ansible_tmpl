#!/bin/bash

GROUP="LPA_UPDATE_D14"
 
ansible $GROUP -i hosts -u root -m ansible.builtin.shell -a "systemctl stop ir_agent.service"
