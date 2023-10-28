#!/bin/bash

ansible-playbook -i hosts-prod 10.add_user_ABD_and_group.yml --extra-vars "variable_host=pg"
