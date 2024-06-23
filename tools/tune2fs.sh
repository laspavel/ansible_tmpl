#!/bin/bash

# /dev/sda1 - имя раздела
# 0 - свободный процент (По умолчанию - 5)

tune2fs -m 0 /dev/sda1