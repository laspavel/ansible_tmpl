#!/bin/bash

GROUP="t1"

ansible-playbook -i inventory.ini main.yml --extra-vars "variable_host=$GROUP"
