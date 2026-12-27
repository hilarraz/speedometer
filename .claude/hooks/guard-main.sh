#!/bin/bash
# Asks before a commit made on main: work reaches it through a branch and a pull request (AGENTS.md, Git).
# bash and jq both come with macOS: nothing to install.

input=$(cat)
command=$(jq -r '.tool_input.command // ""' <<<"$input")
folder=$(jq -r '.cwd // "."' <<<"$input")

commits='(^|[^[:alnum:]_-])git[[:space:]]([^&|;]*[[:space:]])?commit([[:space:]]|$)'
leaves_main='git[[:space:]][^&|;]*(switch[[:space:]]+(-c|--create)|checkout[[:space:]]+-b)[[:space:]]'

[[ $command =~ $commits ]] || exit 0
[[ $command =~ $leaves_main ]] && exit 0
[[ $(git -C "$folder" branch --show-current 2>/dev/null) == main ]] || exit 0
# The first commit of the repository can only be made on main.
git -C "$folder" rev-parse --verify --quiet HEAD >/dev/null || exit 0

jq -n '{
  hookSpecificOutput: {
    hookEventName: "PreToolUse",
    permissionDecision: "ask",
    permissionDecisionReason: "This commits straight on main. Work normally goes on a branch: git switch -c <type>/<subject>, then /commit-and-pr."
  }
}'
