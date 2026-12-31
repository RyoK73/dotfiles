export PATH="$HOME/.local/bin:$PATH"
export EDITOR="nvim"
export LANG="${LANG:-ja_JP.UTF-8}"

# golang
export PATH="$(go env GOBIN):$PATH"

# fzfが隠しファイルも検索する
export FZF_DEFAULT_COMMAND="find -L"

export ZK_NOTEBOOK_DIR="$HOME/dev/zkhub"
