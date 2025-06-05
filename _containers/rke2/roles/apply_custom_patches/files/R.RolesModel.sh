#!/bin/bash

kubectx ASPO2
if [ "$?" -eq "0" ]; then
  files=$(ls R*.*.yaml 2>/dev/null | sort)

  if [ -z "$files" ]; then
    echo "No files matching the pattern R*.*.yaml found."
    exit 0
  fi

  for file in $files; do
    output=$(kubectl apply -f "$file" 2>&1)
    exit_code=$?
    if [ $exit_code -ne 0 ]; then
      echo "$output"
      exit 1
    fi
    sleep 2
  done
else
  echo "Error change context !!!"
  exit 1
fi

