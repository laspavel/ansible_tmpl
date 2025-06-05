#!/bin/bash


ansible-playbook -i hosts main.yml --tags=bastion
# ansible-playbook -i hosts main.yml --tags=prepare --extra-vars "prepare_group=prepare_gr"