#!/bin/bash

kubectx ASPO1
if [ "$?" -eq "0" ]; then
  kubectl -n kube-system patch deployment calico-kube-controllers --patch "$(cat P23.undo_deployment_calico-kube-controllers_patch1.yaml)"
else
  echo "Error change context !!!"
fi





