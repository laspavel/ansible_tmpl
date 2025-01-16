#!/bin/bash

# Cборка RPM пакетов ZFS для Debian 12

if [[ -z "$1" ]]; then
  echo "Script for building RPM packages of ZFS for Debian 12"
  echo 
  echo "Usage: $0 <ZFS version>"
  echo "Example: $0 2.3.0"
  exit 1
fi

AGVERSION=$1

echo "Build container $AGVERSION..."
docker build --no-cache --file zfs_build_deb12.Dockerfile --force-rm --build-arg AGVERSION=$AGVERSION -t zfs_build_deb12 .

echo "Load container..."
docker run --rm -it -v $(pwd)/roles/open_zfs_2/files/deb12:/dist/res zfs_build_deb12 bash -c "mkdir -p /dist/res && rm -rf /dist/res/*.deb && cp /usr/src/*.deb /dist/res"

echo "All OK !!! Files saved in ./roles/open_zfs_2/files/deb12"
