#!/bin/bash

GROUP="start"
ansible-playbook -i hosts 04b.sysstat_utils.yml                     --extra-vars "variable_host=$GROUP"
