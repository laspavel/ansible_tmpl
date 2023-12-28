#!/bin/bash
ansible-playbook -i hosts changepass.yml --extra-vars new_pass=Test12345

