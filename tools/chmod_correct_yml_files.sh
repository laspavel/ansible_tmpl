#!/bin/bash

find . -type f \( ! -iname "*.sh" \) | xargs chmod 664
