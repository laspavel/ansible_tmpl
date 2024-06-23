#!/bin/bash
GROUP="WAVE0"

mkdir -p /tmp/updateos_report2
#python3 xreport2.py
ANSIBLE_STDOUT_CALLBACK=json ansible-playbook -i hosts start_updateos.yml --tags=security --check --extra-vars "variable_host=$GROUP" |tee /tmp/updateos_report2/report.json
python3 xreport1.py security
#rm -rf /tmp/updateos_report2

