#!/bin/bash
# deny-raw-git-push.sh — PreToolUse hook for Claude Code
#
# 生の git push を拒否して、専用スクリプト push-branch を使うよう Claude に返す。
# 連結されたコマンドの中の git push は、分けて実行するよう返す。
#
# このフックは案内専用で、許可は出さない。
# 許可は settings.json の allow ルール (push-branch の呼び出し) だけが出す。
# 検出に失敗しても、許可の経路にはならない。
# クォートは解析しない簡易判定のため、"git" と "push" を含む無関係なコマンドも拒否される。
set -euo pipefail

input=$(cat)

tool_name=$(echo "$input" | jq -r '.tool_name')
command_str=$(echo "$input" | jq -r '.tool_input.command // empty')

if [[ "$tool_name" != "Bash" || -z "$command_str" ]]; then
	exit 0
fi

script_call='^~/\.claude/scripts/push-branch [A-Za-z0-9._/-]+$'
if [[ "$command_str" =~ $script_call ]]; then
	exit 0
fi

if [[ "$command_str" != *git*push* ]]; then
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

if [[ "$command_str" == *[\|\;\&]* || "$command_str" == *$'\n'* ]]; then
	deny "git push は他のコマンドと連結せず、別々の Bash 呼び出しに分けてください。push は ~/.claude/scripts/push-branch <branch> で実行してください。"
fi

deny "git push は直接実行せず、~/.claude/scripts/push-branch <branch> を使ってください。main への push や強制 push は、ユーザーが手動で実行します。"
