#!/bin/bash

# https://stackoverflow.com/questions/4515580/how-do-i-remove-the-old-history-from-a-git-repository

git checkout --orphan temp $1
git commit -m "Truncated history"
git rebase --onto temp $1 master
git branch -D temp