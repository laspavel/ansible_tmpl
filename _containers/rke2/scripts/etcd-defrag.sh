#!/bin/bash

WORKING_DIR="${PWD%/*}"
KUBECONFIG_BASE_PATH="${WORKING_DIR}/cluster_files"
KUBECTL_BIN="${KUBECONFIG_BASE_PATH}/kubectl"

usage() {
    echo "Usage: $0 <cluster_name>"
    echo "Example: $0 cluster1_name"
    echo ""
    echo "This script runs etcd defrag on a Kubernetes cluster."
    echo "The kubeconfig file should be in the format: ${KUBECONFIG_BASE_PATH}/kube_config_<cluster_name>.yml"
    exit 1
}

if [ $# -ne 1 ]; then
    usage
fi

CLUSTER_NAME=$1
KUBECONFIG_PATH="${KUBECONFIG_BASE_PATH}/kube_config_${CLUSTER_NAME}.yml"

if [ ! -f "${KUBECONFIG_PATH}" ]; then
    echo "Error: Kubeconfig file not found: ${KUBECONFIG_PATH}"
    exit 2
fi

echo "Using kubeconfig: ${KUBECONFIG_PATH}"
echo "Running etcd defrag on cluster: ${CLUSTER_NAME}"


ETCD_POD=$(${KUBECTL_BIN} --kubeconfig ${KUBECONFIG_PATH} -n kube-system get pod -l component=etcd --no-headers -o custom-columns=NAME:.metadata.name | head -1)

if [ -z "${ETCD_POD}" ]; then
    echo "Error: No etcd pods found in kube-system namespace"
    exit 3
fi

echo "Found etcd pod: ${ETCD_POD}"
echo "Running defrag command..."

${KUBECTL_BIN} --kubeconfig ${KUBECONFIG_PATH} -n kube-system exec "${ETCD_POD}" -- \
    etcdctl \
    --cert /var/lib/rancher/rke2/server/tls/etcd/server-client.crt \
    --key /var/lib/rancher/rke2/server/tls/etcd/server-client.key \
    --cacert /var/lib/rancher/rke2/server/tls/etcd/server-ca.crt \
    defrag --cluster

if [ $? -eq 0 ]; then
    echo "Defrag completed successfully"
else
    echo "Defrag failed"
    exit 4
fi