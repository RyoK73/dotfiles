#!/bin/bash
# prettier-format.sh — PostToolUse hook for Claude Code
#
# EditとWriteで変更したファイルを、prettierで整形する。
#
# - prettierの設定が見つからないファイルは、何もしない。
# - バージョンをプロジェクトに合わせるため、prettierは次の順で選ぶ。
#   1. package.jsonの依存にあるときは、node_modulesのもの。
#   2. グローバルでないmiseの設定で指定しているときは、miseのもの。
#   3. どちらでもないときは、PATHのもの。
#   1と2で未インストールのときは、別のバージョンを使わず、何もしない。
# - nvimのconform.luaと違い、--configは指定しない。プロジェクトの設定を優先するためである。
# - 整形に失敗したときは終了コード2を返し、エラーをClaudeに渡す。

set -uo pipefail

command -v jq >/dev/null 2>&1 || exit 0

FILE=$(jq -r '.tool_input.file_path // empty')
[ -f "$FILE" ] || exit 0

FILE_DIR=$(cd -- "$(dirname -- "$FILE")" && pwd -P) || exit 0
FILE="$FILE_DIR/$(basename -- "$FILE")"
TOPLEVEL=$(git -C "$FILE_DIR" rev-parse --show-toplevel 2>/dev/null) || TOPLEVEL=""

# $HOMEのpackage.jsonを拾わないように、gitのルートか$HOMEの手前で探索を止める。
project_dirs() {
	local dir="$FILE_DIR"
	while [ "$dir" != "/" ] && [ "$dir" != "$HOME" ]; do
		echo "$dir"
		[ "$dir" = "$TOPLEVEL" ] && return
		dir=$(dirname -- "$dir")
	done
}

declares_prettier() {
	local dir
	while IFS= read -r dir; do
		jq -e '.dependencies.prettier // .devDependencies.prettier' \
			"$dir/package.json" >/dev/null 2>&1 && return 0
	done < <(project_dirs)
	return 1
}

node_modules_prettier() {
	local dir
	while IFS= read -r dir; do
		if [ -x "$dir/node_modules/.bin/prettier" ]; then
			echo "$dir/node_modules/.bin/prettier"
			return 0
		fi
	done < <(project_dirs)
	return 1
}

# 指定なしはnone、導入済みはinstalled、未導入はmissingを出力する。
mise_prettier_state() {
	command -v mise >/dev/null 2>&1 || {
		echo none
		return
	}
	(cd -- "$FILE_DIR" && mise ls --no-global --json 2>/dev/null) |
		jq -er '(.["npm:prettier"] // .prettier // [])
			| if length == 0 then "none" elif any(.installed) then "installed" else "missing" end'
}

find_prettier() {
	if declares_prettier; then
		node_modules_prettier
		return
	fi

	local state
	state=$(mise_prettier_state) || return 1
	case "$state" in
	installed) (cd -- "$FILE_DIR" && MISE_AUTO_INSTALL=false mise which prettier 2>/dev/null) ;;
	none) type -aP prettier | grep -v '/mise/shims/' | head -n 1 ;;
	*) return 1 ;;
	esac
}

PRETTIER=$(find_prettier) || exit 0
[ -n "$PRETTIER" ] || exit 0
"$PRETTIER" --find-config-path "$FILE" >/dev/null 2>&1 || exit 0

# prettierは、.prettierignoreと.gitignoreをカレントディレクトリから読む。
cd -- "${TOPLEVEL:-$FILE_DIR}" || exit 0

"$PRETTIER" --write --ignore-unknown "$FILE" >/dev/null || exit 2
