#!/bin/bash

find rke -type f -print0 | xargs -0 sed -i 's/atxxxxxxt/example/g'
find rke -type f -print0 | xargs -0 sed -i 's/asxx/dom/g'
find rke -type f -print0 | xargs -0 sed -i 's/ASXX/DOM/g'
find rke -type f -print0 | xargs -0 sed -i 's/sXXXX-XXXs/domino/g'
find rke -type f -print0 | xargs -0 sed -i 's/SXXXXXXXs/Domino/g'
find rke -type f -print0 | xargs -0 sed -i 's/docker_pass:.*/docker_pass: "XXXxxxXXX"/g'
find rke -type f -print0 | xargs -0 sed -i 's/rancher_ad_sa_pw:.*/rancher_ad_sa_pw: "XXXxxxXXX"/g'
find rke -type f -print0 | xargs -0 sed -i 's/rancher_ldap_sa_pw:.*/rancher_ldap_sa_pw: "XXXxxxXXX"/g'
find rke -type f -print0 | xargs -0 sed -i 's/rancher_admin_password:.*/rancher_admin_password: "XXXxxxXXX"/g'
find rke -type f -print0 | xargs -0 sed -i 's/rancher_admin_initial_password:.*/rancher_admin_initial_password: "XXXxxxXXX"/g'
find rke -type f -print0 | xargs -0 sed -i 's/rancher_ad_password:.*/rancher_ad_password: "XXXxxxXXX"/g'
find rke -type f -print0 | xargs -0 sed -i 's/rancher_ldap_password:.*/rancher_ldap_password: "XXXxxxXXX"/g'
