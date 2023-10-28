#!/bin/bash

GROUP="start"

ansible-playbook -i hosts 00.sshkeycopy.yml              --ask-pass                     --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 01.selinux_configuration.yml                                  --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 01a.dns_rotate.yml                                            --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 01b.tools_orders_copy.yml                                     --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 03.ca-cert.yml                                                --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 04.base.yml                                                   --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 04a.hyper-v_utils.yml                                         --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 06.zabbix-agent2_v6.yml                                       --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 07.timezone.yml                                               --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 10.edit_dns_Lviv.yml                                          --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 11.rsyslog.yml                                                --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 12.qradar_Lviv.yml                                            --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts /Ansible-Project-ATB/Start_Ansible/-First_Boot-/PIB/pib.yml   --extra-vars "variable_host=$GROUP"
ansible-playbook -i hosts 05.reboot.yml                                                 --extra-vars "variable_host=$GROUP"
