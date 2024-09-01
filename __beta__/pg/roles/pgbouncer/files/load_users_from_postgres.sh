#!/bin/bash
su postgres -c "psql --csv -c \"SELECT CONCAT(pg_shadow.usename, ' ', passwd) FROM pg_shadow;\"" | awk '{print "\""$1"\""" ""\""$2"\""}' |tail -n +2 > /etc/pgbouncer/userlist.txt
echo '"stats" "stats"' >> /etc/pgbouncer/userlist.txt
systemctl reload pgbouncer.service
