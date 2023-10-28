#!/bin/bash

GROUP="test"
ansible-playbook -i hosts  change_dns_Dnepr.yml --extra-vars "variable_host=$GROUP"
