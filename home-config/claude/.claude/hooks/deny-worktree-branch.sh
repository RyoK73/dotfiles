#!/bin/bash
# deny-worktree-branch.sh — PreToolUse hook for Claude Code
#
# エージェントの判断によるworktreeやブランチの作成を拒否して、
# /herdr-start を使うようユーザーに提案する形で Claude に返す。
# 作業場所のルールは rules/common/git-workflow.md にある。
#
# 拒否する対象:
#   - ツール EnterWorktree
#   - ツール Agent の isolation が worktree のもの
#   - Bash のコマンド位置にある git worktree add / git switch -c / git checkout -b / herdr worktree create
# 許可する例外: ~/.claude/herdr/plant.sh <引数> だけの呼び出し (herdr-start の経路)。
#
# このフックは案内専用で、許可は出さない。
# クォートは解析しないため、"; git worktree add" のようなクォート内の文字列も拒否される。
set -euo pipefail

input=$(cat)

tool_name=$(echo "$input" | jq -r '.tool_name')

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

reason="worktreeやブランチは、エージェントの判断で作りません。worktreeで進めたい場合は、ユーザーに /herdr-start の利用を提案してください。指示がなければ、今いる場所で作業します。"

case "$tool_name" in
EnterWorktree)
	deny "$reason"
	;;
Agent)
	isolation=$(echo "$input" | jq -r '.tool_input.isolation // empty')
	if [[ "$isolation" == "worktree" ]]; then
		deny "$reason"
	fi
	exit 0
	;;
Bash)
	command_str=$(echo "$input" | jq -r '.tool_input.command // empty')
	;;
*)
	exit 0
	;;
esac

if [[ -z "$command_str" ]]; then
	exit 0
fi

# herdr-start の経路。連結コマンドは例外にしない。
plant_call='^~/\.claude/herdr/plant\.sh [^|;&$`]+$'
if [[ "$command_str" =~ $plant_call ]]; then
	exit 0
fi

# コマンド位置の検出。区切りは、先頭・改行・| ; & ( ` （&& || $( を含む）。
head=$'(^|[\n|;&(`])[[:space:]]*'
git_opts='git([[:space:]]+-C[[:space:]]+[^[:space:]]+)?[[:space:]]+'

patterns=(
	"${head}${git_opts}worktree[[:space:]]+add([[:space:]]|\$)"
	"${head}${git_opts}switch[[:space:]]+(.*[[:space:]])?(-c|-C|--create|--force-create)([[:space:]]|\$)"
	"${head}${git_opts}checkout[[:space:]]+(.*[[:space:]])?(-b|-B)([[:space:]]|\$)"
	"${head}herdr[[:space:]]+worktree[[:space:]]+create([[:space:]]|\$)"
)

for pattern in "${patterns[@]}"; do
	if [[ "$command_str" =~ $pattern ]]; then
		deny "$reason"
	fi
done

exit 0
