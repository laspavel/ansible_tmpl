#!/bin/bash

./k6 run vault_load_test.js \
  --vus $1 --duration 1m \
  --env MODE=pos-read \
  --env REQUESTS_TOTAL=100 \
  --env VAULT_ADDR=https://prro-vault-t02.example.com
