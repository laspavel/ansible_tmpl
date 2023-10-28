#!/bin/bash

GROUP="start"
ansible-playbook -i hosts1 04a.hyper-v_utils.yml                     --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts1 04b.sysstat_utils.yml                     --extra-vars "variable_host=$GROUP"
