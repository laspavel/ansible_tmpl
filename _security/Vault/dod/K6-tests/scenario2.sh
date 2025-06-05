#!/bin/bash

./k6 run vault_load_test.js \
  --vus 50 --duration 1m \
  --env MODE=combined \
  --env REQUESTS_TOTAL=1000 \
  --env SECRET_WRITE_COUNT=100 \
  --env VAULT_ADDR=https://prro-vault-t02.example.com
