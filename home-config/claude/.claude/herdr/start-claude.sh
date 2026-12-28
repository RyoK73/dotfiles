#!/bin/bash
# briefを所定の場所に移し、指定したherdrペインでClaude Codeを起動して /work #<番号> を始める。
#
# usage (git リポジトリ内で実行する): start-claude.sh <branch> <brief-file> <pane_id> <issue-number>
#   <branch>        対象のブランチ名
#   <brief-file>    specとコードの差分を書いたmdファイル。<repo>.worktree/brief/<branch>.md に移動する
#   <pane_id>       Claude Codeを起動するherdrのペインID(create.shが出力するpane_id)
#   <issue-number>  実装するspec Issueの番号
set -euo pipefail

script_dir=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
branch="${1:-}"
brief_src="${2:-}"
pane_id="${3:-}"
issue_number="${4:-}"

if [[ -z "$branch" || -z "$brief_src" || -z "$pane_id" || -z "$issue_number" ]]; then
	echo "Usage: start-claude.sh <branch> <brief-file> <pane_id> <issue-number>" >&2
	exit 1
elif [[ ! "$branch" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ || "$branch" == *..* ]]; then
	echo "Error: invalid branch name: $branch" >&2
	exit 1
elif [[ ! "$issue_number" =~ ^[0-9]+$ ]]; then
	echo "Error: issue-number must be digits: $issue_number" >&2
	exit 1
elif [[ ! -f "$brief_src" ]]; then
	echo "Error: brief file not found: $brief_src" >&2
	exit 1
fi

brief_dir=$("$script_dir/record-path.sh" brief)
brief_path="$brief_dir/$branch.md"
mv "$brief_src" "$brief_path"

start_prompt="/work #$issue_number $brief_path を読んで、briefの差分を踏まえて実行してください"
# The pane's zsh enables extendedglob, so printf %q would leave "#" unsafe.
escaped_quote="'\\''"
quoted_prompt="'${start_prompt//\'/$escaped_quote}'"
herdr pane run "$pane_id" "claude $quoted_prompt" >/dev/null

echo "brief:     $brief_path"
