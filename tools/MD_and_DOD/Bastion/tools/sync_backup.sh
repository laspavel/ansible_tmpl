#!/bin/bash

/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/home /home/laspavel/sdb1/BASTION > /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/Ansible /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/Ansible_ /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/Ansible-Project-ATB /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/Ansible-zabbix /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/ARCH /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/Dockers /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/etc /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
/usr/bin/rsync -avztr -e 'ssh -i /root/.ssh/laspavel-root' --delete --copy-unsafe-links --exclude-from /etc/tools/exclude_pattern root@b:/root /home/laspavel/sdb1/BASTION >> /tmp/rsync.log 2>&1
