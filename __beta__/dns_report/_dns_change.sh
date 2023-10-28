#!/bin/bash

GROUP="linux_dnepr"
ansible-playbook -i hosts_with_problem_DNS.txt  change_dns_Dnepr.yml --extra-vars "variable_host=$GROUP"

#GROUP="linux_kiev"
#ansible-playbook -i hosts_with_problem_DNS.txt  change_dns_Kiev.yml  --extra-vars "variable_host=$GROUP"
