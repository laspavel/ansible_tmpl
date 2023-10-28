#!/bin/bash

GROUP="start"
#ansible-playbook -i hosts-hw 00.sshkeycopy.yml              --ask-pass --extra-vars "variable_host=$GROUP"
#ansible-playbook -i hosts-hw 01.selinux_configuration.yml              --extra-vars "variable_host=$GROUP"
#ansible-playbook -i hosts-hw 03.ca-cert.yml                            --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts-hw 04.base.yml                               --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts-hw 06.zabbix-agent.yml                       --extra-vars "variable_host=$GROUP"
#ansible-playbook -i hosts-hw 07.timezone.yml                           --extra-vars "variable_host=$GROUP"
#ansible-playbook -i hosts-hw 10.edit_dns_kyiv.yml                      --extra-vars "variable_host=$GROUP"
#ansible-playbook -i hosts-hw 05.reboot_HW.yml                          --extra-vars "variable_host=$GROUP"
#ansible-playbook -i hosts 12.qradar_Dnepr.yml                       --extra-vars "variable_host=$GROUP"
#ansible-playbook -i hosts 13.pib.yml                                --extra-vars "variable_host=$GROUP"