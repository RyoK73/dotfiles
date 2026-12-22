#!/bin/bash
# block-file-commands.sh — PreToolUse hook for Claude Code
#
# Bashツールのコマンド位置にある cat と sed を拒否し、
# Read/Write/Edit ツールを使うようClaudeに伝える。
# クォートは解析しない簡易判定のため、クォート内の "; cat" なども拒否される。
set -euo pipefail

input=$(cat)

tool_name=$(echo "$input" | jq -r '.tool_name')
command_str=$(echo "$input" | jq -r '.tool_input.command // empty')

if [[ "$tool_name" != "Bash" || -z "$command_str" ]]; then
	exit 0
fi

deny() {
	jq -n --arg reason "$1" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: "deny",
      permissionDecisionReason: $reason
    }
  }'
	exit 0
}

# コマンド位置の cat と sed を検出する。
# 区切りは、先頭・改行・| ; & ( ` （&& || $( を含む）と、xargs・find -exec。
separator=$'(^|[\n|;&(`]|(^|[[:space:]])xargs([[:space:]]+(-[^[:space:]]+|\\{\\}|[0-9]+))*[[:space:]]|[[:space:]]-exec(dir)?[[:space:]])'
blocked_pattern="${separator}"'[[:space:]]*(sudo[[:space:]]+)?(/usr/bin/|/bin/)?(cat|sed)([[:space:]]|$)'

if [[ "$command_str" =~ $blocked_pattern ]]; then
	deny "catとsedは使えません。読むならRead、書き換えるならEditかWriteツールを使用してください"
fi

exit 0
