#!/bin/bash

kubectl delete ingress kuard
kubectl delete service kuard
kubectl delete deployment kuard
kubectl config set-context --current --namespace=default
kubectl delete namespace test1

