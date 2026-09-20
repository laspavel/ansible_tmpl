#!/bin/bash

GROUP="yt-test"

ansible-playbook -i inventory.ini main.yml --extra-vars "variable_host=$GROUP"
