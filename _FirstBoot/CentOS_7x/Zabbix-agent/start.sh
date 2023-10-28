#!/bin/bash

GROUP="start"
ansible-playbook -i hosts 00.sshkeycopy.yml              --ask-pass --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 06.zabbix-agent.yml                       --extra-vars "variable_host=$GROUP"
