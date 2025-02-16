#!/bin/bash

# Путь к inventory-файлу
INVENTORY_FILE="hosts"

# Путь к kubeconfig
KUBECONFIG="rke2_config.yaml"

ansible-playbook -i hosts main.yml --tags=uninstall

# Извлекаем список нод из блока [uninstall_nodes]
NODES_TO_DELETE=$(awk '/^\[uninstall_nodes\]/{flag=1; next} /^\[/{flag=0} flag' "$INVENTORY_FILE")

# Проверяем, нашли ли ноды
if [[ -z "$NODES_TO_DELETE" ]]; then
    echo "Нет нод для удаления в группе [uninstall_nodes]. Выход."
    exit 0
fi

# Удаляем ноды
for NODE in $NODES_TO_DELETE; do
    echo "Удаляем ноду: $NODE"
    kubectl --kubeconfig "$KUBECONFIG" delete node "$NODE"
done

echo "Удаление завершено!"