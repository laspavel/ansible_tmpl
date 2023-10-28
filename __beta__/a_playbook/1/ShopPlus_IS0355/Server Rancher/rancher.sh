#!/bin/bash

ansible-playbook -i inventory.ini 0.sshkeycopy.yml           --ask-pass
ansible-playbook -i inventory.ini 1.selinux_conf_disable.yml
ansible-playbook -i inventory.ini 2.firewall_setup.yml
#ansible-playbook -i inventory.ini 3.disable_swap.yml
ansible-playbook -i inventory.ini 4.base.yml
ansible-playbook -i inventory.ini 5.reboot.yml
ansible-playbook -i inventory.ini 6.zabbix-agent.yml
ansible-playbook -i inventory.ini 7.timezone.yml
