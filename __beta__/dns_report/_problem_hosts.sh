#!/bin/bash

python3.6 cmdb2ansible.py


GROUP="TI5"
ansible-playbook -i inventory.ini dns_report.yml --extra-vars "variable_host=$GROUP"

# --- Analiz ---

     in_file="/tmp/log"
    out_file=hosts_with_problem_DNS.txt
EXCLUDE_ADDR="10.0.9.66|10.0.6.100|127.0.0.1"
       DNEPR="10.0.12.|10.0.2.|10.0.6.|10.0.9.|10.10.12.|172.16.0.|172.16.200.|172.16.3.|172.16.50.|172.16.68.|172.16.69.|172.16.70.|172.16.78.|172.25.171.|172.26.2.|172.16.76."
   DNEPR_DMZ="10.10.11."
        KIEV="10.1.6.|172.16.52.|172.16.72.|172.16.73.|172.16.74.|172.26.4.|172.26.74."
    KIEV_DMZ="10.10.10."
        RC11="172.16.34."
  NO_NETWORK="$DNEPR|$DNEPR_DMZ|$KIEV|$KIEV_DMZ|$RC11"


cat $in_file|awk {'print $3 "ansible_host="$9 "ip="$9'}|sed 's/,/ /g'|sed "s/'//g"|column -t|egrep -v "$EXCLUDE_ADDR"                       |sort -u|sed '1s/^/[linux]\n/'               > $out_file
cat $in_file|awk {'print $3 "ansible_host="$9 "ip="$9'}|sed 's/,/ /g'|sed "s/'//g"|column -t|egrep -v "$EXCLUDE_ADDR"|egrep    "$DNEPR"     |sort -u|sed '1s/^/\n[linux_dnepr]\n/'      >> $out_file
cat $in_file|awk {'print $3 "ansible_host="$9 "ip="$9'}|sed 's/,/ /g'|sed "s/'//g"|column -t|egrep -v "$EXCLUDE_ADDR"|egrep    "$KIEV"      |sort -u|sed '1s/^/\n[linux_kiev]\n/'       >> $out_file

cat $in_file|awk {'print $3 "ansible_host="$9 "ip="$9'}|sed 's/,/ /g'|sed "s/'//g"|column -t|egrep -v "$EXCLUDE_ADDR"|egrep    "$DNEPR_DMZ" |sort -u|sed '1s/^/\n[linux_dnepr_dmz]\n/'  >> $out_file
cat $in_file|awk {'print $3 "ansible_host="$9 "ip="$9'}|sed 's/,/ /g'|sed "s/'//g"|column -t|egrep -v "$EXCLUDE_ADDR"|egrep    "$KIEV_DMZ"  |sort -u|sed '1s/^/\n[linux_kiev_dmz]\n/'   >> $out_file
cat $in_file|awk {'print $3 "ansible_host="$9 "ip="$9'}|sed 's/,/ /g'|sed "s/'//g"|column -t|egrep -v "$EXCLUDE_ADDR"|egrep    "$RC11"      |sort -u|sed '1s/^/\n[linux_rc11]\n/'       >> $out_file
cat $in_file|awk {'print $3 "ansible_host="$9 "ip="$9'}|sed 's/,/ /g'|sed "s/'//g"|column -t|egrep -v "$EXCLUDE_ADDR"|egrep -v "$NO_NETWORK"|sort -u|sed '1s/^/\n[linux_no_network]\n/' >> $out_file
