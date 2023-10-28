docker run \
  -p 8083:8083 \
  -e BOOTSTRAP_SERVERS='192.168.121.127:9092,192.168.121.160:9092,192.168.121.144:9092' \
  -e GROUP_ID=1 \
  -e CONFIG_STORAGE_TOPIC=my_connect_configs \
  -e OFFSET_STORAGE_TOPIC=my_connect_offsets \
  -e STATUS_STORAGE_TOPIC=my_connect_statuses  debezium/connect:1.2
 
