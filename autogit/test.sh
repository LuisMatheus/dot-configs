#!/bin/bash

cd ..
status=$(git status)

if [[ ! $status == *"nothing to commit"* ]]; then
	DATE=$(date +"%Y-%m-%d")

	git add .
	git commit -m "auto-commit: $DATE"
	git push

else
	echo "nothing to commit"
fi
