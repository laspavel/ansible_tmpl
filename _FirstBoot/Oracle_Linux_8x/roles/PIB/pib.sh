#!/bin/bash

GROUP="pib"

ansible-playbook -i hosts pib.yml --extra-vars "variable_host=$GROUP"
