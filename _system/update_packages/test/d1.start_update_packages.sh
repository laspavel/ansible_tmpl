#!/bin/bash

GROUP="FIREFOX1"

if [ "$#" -lt 1 ]; then
    echo "Usage: $0 package1,package2,package3,..."
    exit 1
fi

# Second argument is the comma-separated list of packages
PACKAGES=$1

# Convert comma-separated list into an array
IFS=',' read -r -a PACKAGE_ARRAY <<< "$PACKAGES"

# Convert array to a format suitable for Ansible extra-vars
PACKAGE_LIST_JSON=$(printf '"%s",' "${PACKAGE_ARRAY[@]}")
PACKAGE_LIST_JSON="[${PACKAGE_LIST_JSON%,}]"

# Run the ansible-playbook command with the provided group and packages
ansible-playbook -i hosts start_update_packages.yml --extra-vars "variable_host=$GROUP packages_list=$PACKAGE_LIST_JSON"
