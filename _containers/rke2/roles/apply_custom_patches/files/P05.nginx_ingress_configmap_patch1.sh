#!/bin/bash

kubectx ASPO2
if [ "$?" -eq "0" ]; then
  kubectl apply -n ingress-nginx -f P05.nginx_ingress_configmap_patch1.yaml && kubectl delete po --all -n ingress-nginx
else
  echo "Error change context !!!"
  exit 1
fi





