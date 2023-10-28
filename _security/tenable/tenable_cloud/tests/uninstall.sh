#!/bin/bash
ansible-playbook -i inventory.ini deploy_cloud.yml --tags uninstall

