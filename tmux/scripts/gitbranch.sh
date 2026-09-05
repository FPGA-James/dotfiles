#!/bin/bash
branch=$(git -C "$1" branch --show-current 2>/dev/null)
[ -z "$branch" ] && exit 0
echo " $branch"
