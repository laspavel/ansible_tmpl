parted
lsblk
mkfs.ext4 /dev/sdc1
blkid /dev/sdc1
vi /etc/fstab 
mkdir -p /var/lib/pgsql_wal_archive
mount /var/lib/pgsql_wal_archive
df -h

