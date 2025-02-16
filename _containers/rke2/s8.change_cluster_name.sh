#!/bin/bash

# Проверяем, передан ли аргумент (новое имя кластера)
if [ -z "$1" ]; then
  echo "Использование: $0 <KUBECONFIG> <OLD_CLUSTER_NAME> <NEW_CLUSTER_NAME>"
  exit 1
fi

OLD_CLUSTER_NAME=$2
NEW_CLUSTER_NAME="$3"

# Указываем путь к файлу kubeconfig
KUBECONFIG_FILE="$1"

# Создаём резервную копию
cp "$KUBECONFIG_FILE" "$KUBECONFIG_FILE.bak"

# Заменяем "default" на новое имя кластера
sed -i -E "/clusters:/,/users:/ s/name: $OLD_CLUSTER_NAME/name: $NEW_CLUSTER_NAME/g" "$KUBECONFIG_FILE"
sed -i -E "/contexts:/,/users:/ s/cluster: $OLD_CLUSTER_NAME/cluster: $NEW_CLUSTER_NAME/g" "$KUBECONFIG_FILE"
sed -i "s/current-context: $OLD_CLUSTER_NAME/current-context: $NEW_CLUSTER_NAME/g" "$KUBECONFIG_FILE"

echo "Имя кластера успешно изменено на '$NEW_CLUSTER_NAME' в файле $KUBECONFIG_FILE"
