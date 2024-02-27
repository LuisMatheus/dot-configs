#!/bin/bash

script_path=$(dirname "$0")

cd "$script_path" || exit
cd ..

git fetch && git pull

status=$(git status)

if [[ ! $status == *"nothing to commit"* ]]; then

	DATE=$(date +"%Y-%m-%d")

	git add . && git commit -m "changes detected - auto-commit: $DATE" && git push

fi
