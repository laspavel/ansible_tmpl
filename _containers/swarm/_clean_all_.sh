#!/bin/bash

ansible-playbook -i hosts swarm_mode.yml --tags=clean