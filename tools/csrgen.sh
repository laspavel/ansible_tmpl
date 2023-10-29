!#/bin/bash

# Генерация запроса на создание нового сертификата

openssl genrsa -des3 -out example.com.key 2048
openssl rsa -in atbmarket_waf.key -out example.com.key
openssl req -new -key example.com.key -out example.com.csr
openssl rsa -modulus -in example.com.key -noout | openssl sha256
openssl req -modulus -in example.com.csr -noout | openssl sha256
