# claude code関連のalias,function集

# ===
# alias
# ===
alias ccr="claude -r"
alias ccc="claude -c"
alias cce="claude /check-document-en --name '英語チェック'"
alias cchd="claude /herdr-start"

# ===
# function
# ===

# claude codeを通常モードで呼び出す
function cc() {
	if [[ -z "$1" ]]; then
		echo "セッション名を指定してください"
		echo "例：cc session-name"
		return 1
	fi
	wl-copy "$1"
	claude --name "$1"
}

# claude codeを壁打ち(/grill)で呼び出す
function cct() {
	if [[ -z "$1" ]]; then
		echo "セッション名を指定してください"
		echo "例：cct session-name"
		return 1
	fi
	claude /grill --name "think-${1}"
}

# claude codeを/workで呼び出す。引数があれば、作業内容として渡す。
# 例：ccw "ログイン時の401を直して"
function ccw() {
	claude "/work $*"
}

# git-commitスキル付きでclaude codeを呼び出す。引数があれば、コミットのWhyとして渡す。
# 例：ccg "401が出るのはトークン期限切れのため"
function ccg() {
	claude "/git-commit $*" --name 'Git Commit by Claude Code'
}

# claude skill 一覧の呼び出し関数
function skills-tutor() {
	if [[ -f "$HOME/.claude/skills-tutor.md" ]]; then
		cat "$HOME/.claude/skills-tutor.md"
	else
		echo "$HOME/.claude/skills-tutor.mdがありません"
	fi
}
