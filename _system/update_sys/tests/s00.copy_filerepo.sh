#!/bin/bash

GROUP="LPA_UPDATE_D14"

ansible-playbook -i hosts start_updateos.yml --tags=repocopy --extra-vars "variable_host=$GROUP"
