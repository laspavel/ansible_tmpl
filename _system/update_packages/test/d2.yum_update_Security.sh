#!/bin/bash

GROUP="UPDATE_T0"
 
ansible $GROUP -i hosts -u root -m ansible.builtin.shell -a "yum update --security -y --disablerepo="*" --enablerepo=local_ol8_baseos_latest --enablerepo=local_ol8_appstream --enablerepo=local_ol8_UEKR7 --enablerepo=local_ol8_EPEL --enablerepo=local_ol8_EPEL_modular"  -f 10
