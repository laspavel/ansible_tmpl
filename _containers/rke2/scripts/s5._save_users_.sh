#!/bin/bash

#KUBECNTX="ASPO1"
#KUBECFG="cluster_files/kube_config_config_$KUBECNTX.yml"

KUBECNTX=$2
KUBECFG=$1

# Папка для сохранения новых YAML файлов
OUTPUT_USERDIR="UserProfiles"
OUTPUT_ROLEDIR="UserProfiles/RoleBindings"
OUTPUT_ATTRDIR="UserProfiles/UserAttributes"

# Создаем выходную директорию, если ее нет
mkdir -p "$OUTPUT_USERDIR"
mkdir -p "$OUTPUT_ROLEDIR"
mkdir -p "$OUTPUT_ATTRDIR"

# Получаем всех пользователей
users=$(kubectl --kubeconfig=$KUBECFG --context=$KUBECNTX get users.management.cattle.io -o json | jq -c '.items[]')

# Проходим по каждому пользователю
echo "$users" | while read -r user; do
    # Извлекаем необходимые поля
    name=$(echo "$user" | jq -r '.metadata.name')
    displayName=$(echo "$user" | jq -r '.displayName')
    creationTimestamp=$(echo "$user" | jq -r '.metadata.creationTimestamp')
    uid=$(echo "$user" | jq -r '.metadata.uid')
    principalIds=$(echo "$user" | jq -r '.principalIds[]')

    # Создаем новый файл для пользователя
    cat <<EOL > "$OUTPUT_USERDIR/$displayName.yaml"
apiVersion: management.cattle.io/v3
description: $displayName
displayName: $displayName
enabled: true
kind: User
metadata:
  annotations:
    authz.management.cattle.io/creator-role-bindings: '{"created":["user"],"required":["user"]}'
    lifecycle.cattle.io/create.mgmt-auth-users-controller: 'true'
  creationTimestamp: $creationTimestamp
  finalizers:
    - controller.cattle.io/mgmt-auth-users-controller
  generation: 1
  labels:
    ${uid}: hashed-principal-name
    cattle.io/creator: norman
  name: $name
  uid: $uid
mustChangePassword: false
principalIds:
$(echo "$principalIds" | sed 's/^/  - /')
spec: {}
status:
  conditions:
    - lastUpdateTime: '$creationTimestamp'
      status: 'True'
      type: InitialRolesPopulated
EOL

    echo "Created: $displayName.yaml"
    cat <<EOL > "$OUTPUT_ROLEDIR/RB_$displayName.yaml"
apiVersion: management.cattle.io/v3
kind: GlobalRoleBinding
metadata:
  name: ${name}-admin-role-binding
userName: ${name}
globalRoleName: admin
EOL
    echo "Created: rolebinding_$displayName.yaml"

done


# Получаем все имена пользователей из ресурсов userattributes.management.cattle.io
user_attributes=$(kubectl --kubeconfig=$KUBECFG --context=$KUBECNTX get userattributes.management.cattle.io -o json)

# Проходим по каждому пользователю
for name in $(echo "$user_attributes" | jq -r '.items[].metadata.name'); do
    # Извлекаем principalId и username для openldap с помощью jq
    principalId=$(echo "$user_attributes" | jq -r ".items[] | select(.metadata.name == \"$name\") | .ExtraByProvider.openldap.principalid[0]")
    username=$(echo "$user_attributes" | jq -r ".items[] | select(.metadata.name == \"$name\") | .ExtraByProvider.openldap.username[0]")

    # Проверяем, что имя не пустое
    if [ -n "$name" ]; then
        # Создаем новый файл с нужной структурой
        cat <<EOL > "$OUTPUT_ATTRDIR/UA_$username.yaml"
apiVersion: management.cattle.io/v3
kind: UserAttribute
metadata:
  name: ${name}
  ownerReferences:
    - apiVersion: management.cattle.io/v3
      kind: User
      name: ${name}
      uid: xxxxxx
ExtraByProvider:
  openldap:
    principalid:
      - ${principalId}
    username:
      - ${username}
GroupPrincipals:
  openldap:
    Items: null
EOL
        echo "Created: userattribute_$username.yaml"
    fi
done

echo "All OK !!!"
