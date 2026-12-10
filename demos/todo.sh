#!/bin/sh
# A todo list in a few lines of shell: opcp listen publishes it with todo.json
# and prints each call; this adds the task and redraws the list.
#   todo.sh LIST
list=$1; here=$(cd "$(dirname "$0")" && pwd)
draw() { printf '\033[?25l'; clear; printf '\n  \033[1mTodo\033[0m\n\n'; sed 's/^/  ☐ /' "$list"; }
draw
opcp listen --manifest "$here/todo.json" org.example.Todo 2>/dev/null | while IFS= read -r line; do
    case $line in
    "  arguments: "*)
        printf '%s' "${line#  arguments: }" | python3 -c 'import json, sys; print(json.load(sys.stdin)["text"])' >> "$list"
        draw ;;
    esac
done
