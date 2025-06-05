#!/bin/bash

GROUP="UPDATE_T1"

ansible-playbook -i hosts start_updateos.yml --tags=local_update --extra-vars "variable_host=$GROUP"
