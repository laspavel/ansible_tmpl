#!/bin/bash
GROUP="WAVE0"

mkdir -p /tmp/updateos_report2
# python3 xreport2.py
ANSIBLE_STDOUT_CALLBACK=json ansible-playbook -i hosts start_updateos.yml --tags=bugfix --check --extra-vars "variable_host=$GROUP" |tee /tmp/updateos_report2/report.json
python3 xreport1.py bugfix
rm -rf /tmp/updateos_report2

