#!/bin/bash

GROUP="yt-prod"

ansible-playbook -i inventory.ini main.yml --extra-vars "variable_host=$GROUP"
