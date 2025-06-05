#!/bin/bash

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <ClusterName>"
    exit 1
fi

ClusterName="$1"
#ansible-galaxy collection install -r requirements.yml -p ./.collections
ansible-playbook -i inventory/$ClusterName $ClusterName.yml --tags=uninstall-rancher
