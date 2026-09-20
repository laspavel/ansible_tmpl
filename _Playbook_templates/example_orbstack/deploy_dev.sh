#!/bin/bash

GROUP="yt-dev"

ansible-playbook -i inventory.ini main.yml --extra-vars "variable_host=$GROUP"
