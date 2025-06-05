#!/bin/bash

GROUP="UPDATE_T1"

ansible-playbook -i hosts start_updateos.yml --tags=security --extra-vars "variable_host=$GROUP"
