#!/bin/bash
ansible-playbook -i inventory.ini deploy_onprem.yml --tags uninstall

