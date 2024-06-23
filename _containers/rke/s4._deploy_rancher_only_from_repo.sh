#!/bin/bash

ansible-playbook -i hosts main.yml --tags=rancher_only_from_repo