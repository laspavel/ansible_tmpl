#!/bin/bash

GROUP="group1"

ansible-playbook -i hosts example.yml --extra-vars "variable_host=$GROUP"
