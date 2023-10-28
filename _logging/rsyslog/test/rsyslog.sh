#!/bin/bash

GROUP="haproxy"
ansible-playbook -i hosts rsyslog.yml --extra-vars "variable_host=$GROUP"
