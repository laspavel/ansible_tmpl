#!/bin/bash

kubectx ASPO1
if [ "$?" -eq "0" ]; then
  kubectl -n kube-system patch deployment coredns --patch "$(cat P10.undo_deployment_coredns_patch1.yaml)"
else
  echo "Error change context !!!"
  exit 1
fi





