#!/bin/bash

# Cборка RPM пакетов ZFS для OL8

if [[ -z "$1" ]]; then
  echo "Script for building RPM packages of ZFS for Oracle Linux 8"
  echo 
  echo "Usage: $0 <ZFS version>"
  echo "Example: $0 2.3.0"
  exit 1
fi

AGVERSION=$1

echo "Build container $AGVERSION..."
docker build --no-cache --file zfs_build_rpm8.Dockerfile --force-rm --build-arg AGVERSION=$AGVERSION -t zfs_build_rpm8 .

echo "Load container..."
docker run --rm -it -v $(pwd)/roles/open_zfs_2/files/rpm8:/dist/res zfs_build_rpm8 bash -c "mkdir -p /dist/res && rm -rf /dist/res/*.rpm && cp /usr/src/zfs-$AGVERSION/*.rpm /dist/res"

echo "All OK !!! Files saved in ./roles/open_zfs_2/files/rpm8"
