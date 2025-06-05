#!/bin/bash

while true; do
  ./k6 run vault_load_test.js \
    --vus 100 --duration 1m \
    --env MODE=pos-read \
    --env REQUESTS_TOTAL=5000 \
    --env VAULT_ADDR=https://prro-vault-t02.example.com
  sleep 900
  rm -rf jwt_tokens.txt
  rm -rf jwt_tokens2.txt
  ./gen-adfs.py 1000
  ./gen-adfs2.py 1000
  sleep 10
done
