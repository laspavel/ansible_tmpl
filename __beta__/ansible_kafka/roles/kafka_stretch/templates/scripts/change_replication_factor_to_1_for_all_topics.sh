#!/bin/bash
ids=1,2,3
jsonfile=/tmp/increase-replication-factor.json
repl_factor_default=3
IFS=$'\n'
for info_line in `/home/kafka/kafka/bin/kafka-topics.sh --describe --zookeeper 127.0.01:2181 |grep ReplicationFactor`; do
  topicname=`echo $info_line| awk '{print $2}'`
  repl_factor=`echo $info_line |awk -F 'ReplicationFactor: ' '{print $2}' |awk '{print $1}'`
  if [ $repl_factor == $repl_factor_default ]; then continue; fi
  partitions=`/home/kafka/kafka/bin/kafka-topics.sh --describe --zookeeper 127.0.01:2181 --topic $topicname |grep "PartitionCount: " |sed s/.*"PartitionCount: "//g |awk '{print $1}'`
  echo "$topicname $partitions"
  echo "{\"version\":1," > $jsonfile
  echo "  \"partitions\":[" >> $jsonfile
  for ((i=0; i < $partitions; i++)); do
   if [ $(($partitions - 1)) != $i ]; then
      echo "     {\"topic\":\"$topicname\",\"partition\":$i,\"replicas\":[$ids]}," |sed s/',.,.]'/']'/g >> $jsonfile
    else
      echo "     {\"topic\":\"$topicname\",\"partition\":$i,\"replicas\":[$ids]}" |sed s/',.,.]'/']'/g >> $jsonfile
    fi
    ids=${ids:2},${ids:0:1}
  done
  echo "]}" >> $jsonfile

  function reassign-partition {
  result=`/home/kafka/kafka/bin/kafka-reassign-partitions.sh --zookeeper localhost:2181 --reassignment-json-file /tmp/increase-replication-factor.json --execute`
  if `echo "$result" |grep "Successfully started reassignment" > /dev/null`; then
    echo "ok"
  else
    sleep 10
    echo "waiting ..."
    reassign-partition
  fi
  }

  reassign-partition
done
