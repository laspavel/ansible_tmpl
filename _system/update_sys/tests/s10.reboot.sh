#!/bin/bash

GROUP="LPA_UPDATE_D12"

ansible-playbook -i hosts start_updateos.yml --tags=reboot --extra-vars "variable_host=$GROUP"
