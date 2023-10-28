#!/bin/bash

#ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=kafka"
#ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=pg"
#ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=k8s-cli"
#ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=k8s-rke-master"
#ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=k8s-rke-worker"

ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=k8s-cli"
ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=rke-master"
ansible-playbook -i hosts-dev 10.add_user_asu_and_group.yml --extra-vars "variable_host=rke-worker"
