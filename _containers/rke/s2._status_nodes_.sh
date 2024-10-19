#!/bin/bash

KUBECNTX="ASPO1"
KUBECFG="cluster_files/kube_config_config_$KUBECNTX.yml"
kubectl --kubeconfig=$KUBECFG --context=$KUBECNTX get nodes
