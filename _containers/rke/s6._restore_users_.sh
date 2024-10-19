#!/bin/bash

KUBECNTX="ASPO1"
KUBECFG="cluster_files/kube_config_config_$KUBECNTX.yml"

# Папка с YAML файлами UserAttributes, RoleBindings, UserAttribute
INPUT_USERDIR="UserProfiles"
INPUT_ROLEDIR="UserProfiles/RoleBindings"
INPUT_ATTRDIR="UserProfiles/UserAttributes"

for file in "$INPUT_USERDIR"/*.yaml; do
    kubectl --kubeconfig=$KUBECFG apply -f "$file"
done
sleep 2

for file in "$INPUT_ROLEDIR"/*.yaml; do
    kubectl --kubeconfig=$KUBECFG apply -f "$file"
done
sleep 2

# Получаем пользователей из нового кластера
users=$(kubectl --kubeconfig=$KUBECFG --context=$KUBECNTX get users.management.cattle.io -o json)

# Проходим по каждому файлу
for file in "$INPUT_ATTRDIR"/*.yaml; do
    # Извлекаем имя пользователя из YAML
    user=$(awk '/^  name: /{print $2}' "$file")

    # Получаем текущий UID пользователя из кластера
    user_uid=$(echo "$users" | jq -r ".items[] | select(.metadata.name == \"$user\") | .metadata.uid")

    # Обновляем поле uid в ownerReferences
    sed -i "s/uid: .*/uid: $user_uid/" "$file"
done

echo "UserAttributes updated with correct UIDs."

sleep 2

for file in "$INPUT_ATTRDIR"/*.yaml; do
    kubectl --kubeconfig=$KUBECFG apply -f "$file"
done

echo "ALL OK !!!"



