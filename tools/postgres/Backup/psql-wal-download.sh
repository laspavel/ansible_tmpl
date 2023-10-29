#!/bin/bash

/usr/bin/rsync -v -r --delete-before sh-db-main-p01://var/lib/pgsql/wal_archive/ /var/lib/pgsql/Dnepr-wal_archive
chown postgres:postgres -R /var/lib/pgsql/Dnepr-wal_archive
