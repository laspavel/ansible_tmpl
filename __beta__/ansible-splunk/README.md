Role Name
=========

Ansible playbook for install Splunk forwarder

Requirements
------------

Any pre-requisites that may not be covered by Ansible itself or the role should be mentioned here. For instance, if the role uses the EC2 module, it may be a good idea to mention in this section that the boto package is required.

Role Variables
--------------

None

Dependencies
------------

None

Example Playbook
----------------

    - name: SplunkPlaybook
      hosts: splunkhosts
      become: true
      remote_user: root
      gather_facts: true
      roles:
	- ansible-splunk

License
-------

BSD

Author Information
------------------

https://github.com/laspavel