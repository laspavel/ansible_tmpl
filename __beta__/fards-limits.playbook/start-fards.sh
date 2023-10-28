#!/bin/bash

GROUP="fards"
ansible-playbook -i hosts 00.sshkeycopy.yml              --ask-pass --extra-vars "variable_host=$GROUP"
