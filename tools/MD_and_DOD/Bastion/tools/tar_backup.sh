#!/bin/bash

DATADIR=/home/laspavel/sdb1
DAYD=6

cd $DATADIR
tar -czvf $DATADIR/BAK/b-`date +%F--%H-%M`.tgz BASTION
if [[ $? -gt 0 ]];then
    exit 1
fi
find $DATADIR/BAK/ -type f -atime +$DAYD -delete
