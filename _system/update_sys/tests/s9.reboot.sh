#!/bin/bash

GROUP="WAVE0"

ansible-playbook -i hosts start_updateos.yml --tags=reboot --extra-vars "variable_host=$GROUP"
