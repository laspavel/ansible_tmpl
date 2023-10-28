#!/bin/bash

#ansible-playbook -i hosts-prod ha.yml
ansible-playbook -i hosts-prod ha.yml --limit sh-ha-main-p02
