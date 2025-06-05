## Як задеплоїти новий кластер RKE2

1. Створити inventory file в папці ```./inventory```, з ім'ям кластера, для прикладу - ```./inventory/aspo2-test```. За основу беремо ```template-cluster```


2. В ```./group_vars``` створюємо папку по імені кластера з двома файлами ```all.yaml``` та ```patches.yml```:
```
├── group_vars
│   ├── aspo2-test
│   │   ├── all.yaml
│   │   └── patches.yml
```
          
3. Налаштовуємо усі потрібні параметри в  ```all.yaml``` та ```patches.yml```

4. Створюємо playbook по імені кластера, для прикладу ```aspo2-test.yml```, за основу беремо ```template-playbook.yml```

5. В playbook обовязково міняємо ```vars_files``` на файли які створили в п.3
```
vars_files:
  - ./group_vars/aspo2-test/all.yaml
  - ./group_vars/aspo2-test/patches.yml
```
6. Деплоїмо новий кластер:
```
ansible-playbook aspo2-test.yml --tags=new-cluster -i ./inventory/aspo2-test
```

## TL;DR
Кожен кластер має свій унікальний:
1. inventory file
2. Файли налаштування ```all.yml``` та ```patches.yml```
3. Playbook файл


## Опис усіх Ansible тегів

```new-cluster``` - деплой нового кластера, ця роль запускається лише один раз коли потрібно розгорнути кластер з нуля.

```add-node``` - додавання нової ноди в існуючий кластер, для того щоб роль коректно відпрацювала, нову ноду потрібно додати в inventory в групу ```[new_nodes]``` та в потрібну групу ```[masters]``` чи ```[workers]```(залежно яку роль відіграє нода)

```rebuild``` - ребілд кластера лише у випадку якщо змінились якісь налаштування в конфігурації RKE2 або на приклад маємо якісь проблеми з нодою, щось десь не стартує і т.д.

```patch``` - конфігурація патчів, якщо потрібно включили/виключити якийсь патч, або додати новий

```remove-node``` - видалення ноди з кластера. Операція включає в себе видалення усіх файлів з ноди і видалення самої ноди з кластера. Перед видаленням, ноді автоматично робиться drain, опціонально можна передати наступні параметри в цей процес:
```
- node_force_removal - true/false (default - false)
- terminate_grace_period - seconds, if not specified, the default grace period for the object type will be used. The value zero indicates delete immediately.
- disable_eviction - true/false (default - false) - Forces drain to use delete rather than evict.
- delete_emptydir_data - true/false (default true)
- ignore_daemonsets - true/false (default true)
```

```restore-users``` - відновлення юзерів rancher-ui

```backup-users``` - бекапування юзерів rancher-ui

```deploy-rancher``` - деплой rancher-ui

```uninstall-rancher``` - видалення rancher-ui з кластера

```deploy-velero``` - деплой velero backup, налаштування а також розклад бекапу можна дивитися в ```./roles/velero/defaults/main.yml```, якщо потрібно змінити якісь налаштування то робимо це в ```./group_vars/{cluster_name}/all.yml```

Перед деплоєм Velero потрібно створити файлик `./cluster_files/credentials-velero-{cluster-name}` з кредами до s3 у наступному форматі:

```
[default]
aws_access_key_id = mykeyid
aws_secret_access_key = myaccesskey
```


```remove-velero``` - видалення velero з кластера

## DEBUG

`journalctl -u rke2-server` or `journalctl -u rke2-agent`

`containerd` logs - `/var/lib/rancher/rke2/agent/containerd/containerd.log`

`kubelet` logs - `/var/lib/rancher/rke2/agent/logs/kubelet.log`

Etcd and the Kubernetes control-plane components run as static Pods in the `kube-system` namespace.

Logs from each Kubernetes Pod can be accessed with `kubectl`:

```
/var/lib/rancher/rke2/bin/kubectl --kubeconfig /etc/rancher/rke2/rke2.yaml logs -n kube-system -l component=kube-apiserver
```


Logs from each container are written to `/var/log/pods` or can be accessed with `crictl`:


```
export CONTAINER_RUNTIME_ENDPOINT=unix:///run/k3s/containerd/containerd.sock
# list running containers
/var/lib/rancher/rke2/bin/crictl ps
# get logs from container by container id
/var/lib/rancher/rke2/bin/crictl logs <container_id>
```



### Troubleshooting etcd Nodes

#### Checking if the etcd Container is Running

```
[root@aspo2-k8m-t01 ~]# export CRI_CONFIG_FILE=/var/lib/rancher/rke2/agent/etc/crictl.yaml
[root@aspo2-k8m-t01 ~]# /var/lib/rancher/rke2/bin/crictl ps --name etcd
CONTAINER           IMAGE               CREATED             STATE               NAME                ATTEMPT             POD ID              POD
ccdb465f6e5ba       54ded2f8ccfa9       4 weeks ago         Running             etcd                0                   93794ebb3e3d9       etcd-aspo2-k8m-t01
```

#### etcd Container Logging

```
export CRI_CONFIG_FILE=/var/lib/rancher/rke2/agent/etc/crictl.yaml
/var/lib/rancher/rke2/bin/crictl logs  ccdb465f6e5ba
```
Check log for:

```
"msg":"prober found high clock drift"
```

#### Check etcd Members on all Nodes

Output should contain all the nodes with the etcd role and the output should be identical on all nodes.

```
for etcdpod in $(kubectl -n kube-system get pod -l component=etcd --no-headers -o custom-columns=NAME:.metadata.name); do kubectl -n kube-system exec $etcdpod -- etcdctl --cert /var/lib/rancher/rke2/server/tls/etcd/server-client.crt --key /var/lib/rancher/rke2/server/tls/etcd/server-client.key --cacert /var/lib/rancher/rke2/server/tls/etcd/server-ca.crt member list; done
```

#### Check Endpoint Status

The values for RAFT TERM should be equal and RAFT INDEX should be not be too far apart from each other.

```
export CRI_CONFIG_FILE=/var/lib/rancher/rke2/agent/etc/crictl.yaml
etcdcontainer=$(/var/lib/rancher/rke2/bin/crictl ps --label io.kubernetes.container.name=etcd --quiet)
/var/lib/rancher/rke2/bin/crictl exec $etcdcontainer etcdctl --cert /var/lib/rancher/rke2/server/tls/etcd/server-client.crt --key /var/lib/rancher/rke2/server/tls/etcd/server-client.key --cacert /var/lib/rancher/rke2/server/tls/etcd/server-ca.crt endpoint status --cluster --write-out=table
```

Example output:

```
+------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
|        ENDPOINT        |        ID        | VERSION | DB SIZE | IS LEADER | IS LEARNER | RAFT TERM | RAFT INDEX | RAFT APPLIED INDEX | ERRORS |
+------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
| https://10.0.2.32:2379 | b906479ba39386a7 |  3.5.18 |   25 MB |     false |      false |         2 |   16080722 |           16080722 |        |
| https://10.0.2.33:2379 | bbe015f837805a0a |  3.5.18 |   25 MB |     false |      false |         2 |   16080722 |           16080722 |        |
| https://10.0.2.31:2379 | f1af3c693106c838 |  3.5.18 |   25 MB |      true |      false |         2 |   16080722 |           16080722 |        |
+------------------------+------------------+---------+---------+-----------+------------+-----------+------------+--------------------+--------+
```

#### Check Endpoint Health

```
export CRI_CONFIG_FILE=/var/lib/rancher/rke2/agent/etc/crictl.yaml
etcdcontainer=$(/var/lib/rancher/rke2/bin/crictl ps --label io.kubernetes.container.name=etcd --quiet)
/var/lib/rancher/rke2/bin/crictl exec $etcdcontainer etcdctl --cert /var/lib/rancher/rke2/server/tls/etcd/server-client.crt --key /var/lib/rancher/rke2/server/tls/etcd/server-client.key --cacert /var/lib/rancher/rke2/server/tls/etcd/server-ca.crt endpoint health --cluster --write-out=table
```

Example output:

```
+------------------------+--------+------------+-------+
|        ENDPOINT        | HEALTH |    TOOK    | ERROR |
+------------------------+--------+------------+-------+
| https://10.0.2.32:2379 |   true |  5.47888ms |       |
| https://10.0.2.33:2379 |   true | 5.491681ms |       |
| https://10.0.2.31:2379 |   true | 3.865738ms |       |
+------------------------+--------+------------+-------+
```


### etcd maintenance

```
Etcd is automatically compacted by the apiserver every 5 minutes, and is defragmented on startup with RKE2.
```

#### manual defragmentation

```
kubectl -n kube-system exec $(kubectl -n kube-system get pod -l component=etcd --no-headers -o custom-columns=NAME:.metadata.name | head -1) -- etcdctl --cert /var/lib/rancher/rke2/server/tls/etcd/server-client.crt --key /var/lib/rancher/rke2/server/tls/etcd/server-client.key --cacert /var/lib/rancher/rke2/server/tls/etcd/server-ca.crt defrag --cluster
```

example output:

```
Finished defragmenting etcd member[https://10.0.2.32:2379]
Finished defragmenting etcd member[https://10.0.2.33:2379]
Finished defragmenting etcd member[https://10.0.2.31:2379]
```



## Zabbix deployment

### to install zabbix

1. set variable ```zabbix_enabled: true```
2. set variable ```zabbix_nodeport_enabled: true``` if need NodePort patch
3. create helm values file in ```group_vars/<cluster_name>/zabbix/values.yaml```
4. run cluster playbook with ```--tags=zabbix```
5. service token will be saved in ```cluster_files/<cluster_name>/zabbix/zabbix-token.txt```


### to update zabbix values

1. update helm values in ```group_vars/<cluster_name>/zabbix/values.yaml```
2. run cluster playbook with ```--tags=zabbix```


### to uninstall zabbix

1. set variable ```zabbix_enabled: false```
2. run cluster playbook with ```--tags=zabbix```


### to rollback zabbix NodePort patch

1. unset ```zabbix_nodeport_enabled: true```
2. run cluster playbook with ```--tags=zabbix```
