#!/bin/bash
# herdr-label.sh — Stop hook for Claude Code
#
# herdrが保持しているClaude Codeの作業名(terminal_title_stripped)を、
# 英語のスラッグに変換し、ペイン名とagent名に設定する。セッションごとに1回だけ実行する。
#
# - herdrの外、サブエージェント、タイトル未生成の場合は何もしない。
# - スラッグの生成に数秒かかるため、バックグラウンドで実行してStopを待たせない。
# - 設定に失敗したときはロックを外し、次のStopで再試行する。
# - agent名は [a-z][a-z0-9_-]{0,31} で、生きているagentの中で一意である必要がある。

set -uo pipefail

[ "${HERDR_ENV:-}" = "1" ] || exit 0
[ -n "${HERDR_PANE_ID:-}" ] || exit 0
command -v herdr >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0
command -v claude >/dev/null 2>&1 || exit 0

INPUT=$(cat)

# サブエージェントのStopでは何もしない
if [ -n "$(echo "$INPUT" | jq -r '.agent_id // empty')" ]; then
	exit 0
fi

SESSION_ID=$(echo "$INPUT" | jq -r '.session_id // empty')
[ -n "$SESSION_ID" ] || exit 0

TITLE=$(herdr agent get "$HERDR_PANE_ID" 2>/dev/null |
	jq -r '.result.agent.terminal_title_stripped // empty')
[ -n "$TITLE" ] || exit 0

# Claude Codeの既定タイトルのままなら、要約が生成されるまで待つ
[ "$TITLE" = "Claude Code" ] && exit 0

# mkdirが成功した1プロセスだけが実行する。成功時はロックを残し、再実行を防ぐ
LOCK_DIR="${XDG_RUNTIME_DIR:-/tmp}/claude-herdr-label"
LOCK="$LOCK_DIR/$SESSION_ID"
mkdir -p "$LOCK_DIR" || exit 0
mkdir "$LOCK" 2>/dev/null || exit 0

label_pane_and_agent() {
	local slug
	cd "$LOCK_DIR" || return 1
	# herdr用の環境変数を外し、子のclaudeがherdrのフックを動かさないようにする
	slug=$(printf '%s' "$TITLE" |
		env -u HERDR_ENV -u HERDR_PANE_ID -u HERDR_SOCKET_PATH -u HERDR_TAB_ID -u HERDR_WORKSPACE_ID \
			claude -p --model haiku \
			--tools "" --setting-sources "" --strict-mcp-config \
			--disable-slash-commands --no-session-persistence \
			"次の作業名を、英語の短いスラッグ1つに変換してください。小文字の英数字とハイフンだけを使い、3語以内にしてください。スラッグ以外は何も出力しないでください。" \
			2>/dev/null)

	slug=$(printf '%s' "$slug" | tr '[:upper:]' '[:lower:]' | tr -c 'a-z0-9-' '-' |
		sed 's/--*/-/g; s/^[^a-z]*//; s/-*$//' | cut -c1-32 | sed 's/-*$//')
	[ -n "$slug" ] || return 1

	herdr pane rename "$HERDR_PANE_ID" "$slug" >/dev/null 2>&1 || return 1

	# 名前が他のagentと重複したときは、セッションIDの先頭4文字を付けて再試行する
	if ! herdr agent rename "$HERDR_PANE_ID" "$slug" >/dev/null 2>&1; then
		herdr agent rename "$HERDR_PANE_ID" "$(printf '%s' "$slug" | cut -c1-27 | sed 's/-*$//')-${SESSION_ID:0:4}" >/dev/null 2>&1 || return 1
	fi
}

(
	label_pane_and_agent || rmdir "$LOCK" 2>/dev/null
) >/dev/null 2>&1 &
disown 2>/dev/null

exit 0
