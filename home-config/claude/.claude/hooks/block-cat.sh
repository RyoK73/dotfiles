#!/bin/bash
# block-cat.sh — PreToolUse hook for Claude Code
#
# Bashツールのコマンド位置にある cat を拒否し、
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

# コマンド位置の cat を検出する。
# 区切りは、先頭・改行・| ; & ( ` （&& || $( を含む）。
cat_pattern=$'(^|[\n|;&(`])[[:space:]]*(sudo[[:space:]]+)?(/usr/bin/|/bin/)?cat([[:space:]]|$)'

if [[ "$command_str" =~ $cat_pattern ]]; then
	deny "catの代わりにRead/Write/Editツールを使用してください"
fi

exit 0
