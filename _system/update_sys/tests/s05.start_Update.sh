#!/bin/bash

GROUP="LPA_UPDATE_D10"

ansible-playbook -i hosts start_updateos.yml --tags=update --extra-vars "variable_host=$GROUP"
