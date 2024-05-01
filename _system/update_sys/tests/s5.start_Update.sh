#!/bin/bash

GROUP="WAVE0"

ansible-playbook -i hosts start_updateos.yml --tags=update --extra-vars "variable_host=$GROUP"
