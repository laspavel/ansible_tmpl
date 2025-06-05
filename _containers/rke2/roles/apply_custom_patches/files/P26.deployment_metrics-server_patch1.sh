#!/bin/bash

kubectx ASPO2
if [ "$?" -eq "0" ]; then
  kubectl -n kube-system patch deployment metrics-server --patch "$(cat P26.deployment_metrics-server_patch1.yaml)"
else
  echo "Error change context !!!"
  exit 1
fi





