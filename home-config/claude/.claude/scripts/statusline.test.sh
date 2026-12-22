#!/bin/bash
# statusline.test.sh — statusline.sh の振る舞いを確認するテスト。
#
# 使い方: bash statusline.test.sh
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
statusline="$script_dir/statusline.sh"

work=$(mktemp -d "${TMPDIR:-/tmp}/statusline-test.XXXXXX")
trap 'rm -rf -- "$work"' EXIT

export HOME="$work/home"
export GIT_CEILING_DIRECTORIES="$work"
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.invalid
export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.invalid

mkdir -p "$HOME/repo" "$HOME/my repo" "$HOME/detached" "$HOME/unborn" "$HOME/plain" "$HOME-other"
for repo in "$HOME/repo" "$HOME/detached"; do
	git -C "$repo" init -q
	git -C "$repo" symbolic-ref HEAD refs/heads/main
	git -C "$repo" commit -q --allow-empty -m init
done
git -C "$HOME/detached" checkout -q --detach
git -C "$HOME/unborn" init -q
git -C "$HOME/unborn" symbolic-ref HEAD refs/heads/main

esc=$'\033'
blue=$'\033[34m'
reset=$'\033[0m'

pass=0
failed=0

report() {
	local name="$1" ok="$2"
	if [[ "$ok" == true ]]; then
		echo "ok   - $name"
		pass=$((pass + 1))
	else
		echo "FAIL - $name"
		printf '       出力: %q\n' "$raw"
		failed=$((failed + 1))
	fi
}

# run <json> は、出力を raw に、ANSI エスケープを除いた出力を plain に入れる。
run() {
	raw=$(printf '%s' "$1" | bash "$statusline" 2>&1)
	status=$?
	plain=$(printf '%s' "$raw" | sed "s/${esc}\[[0-9;]*m//g")
}

in_dir() {
	printf '{"workspace":{"current_dir":"%s"}}' "$1"
}

check() {
	if "$@"; then ok=true; else ok=false; fi
}

run "$(
	cat <<JSON
{"vim":{"mode":"NORMAL"},
 "workspace":{"current_dir":"$HOME/repo"},
 "model":{"display_name":"Sonnet 5.6"},
 "context_window":{"used_percentage":32},
 "rate_limits":{"five_hour":{"used_percentage":45,"resets_at":64800},
                "seven_day":{"used_percentage":12,"resets_at":1036800}}}
JSON
)"
expected="✏️ NORMAL
📁 ~/repo 🌱 main
🤖 Sonnet 5.6"
check [ "$status:$plain" = "0:$expected" ]
report "全項目があればモード、場所とブランチ、モデルの3行を表示する" "$ok"

run '{"model":{"display_name":"Sonnet 5.6"}}'
check [ "$plain" = "🤖 Sonnet 5.6" ]
report "モデルしかなければモデルの行だけを表示する" "$ok"

run '{}'
check [ "$status:$plain" = "0:" ]
report "値がなければ何も表示しない" "$ok"

for branch in main master; do
	git -C "$HOME/unborn" symbolic-ref HEAD "refs/heads/$branch"
	run "$(in_dir "$HOME/unborn")"
	check [ "$raw" = "📁 ~/unborn ${blue}🌱 $branch${reset}" ]
	report "ブランチが${branch}ならブランチだけを青色にする" "$ok"
done
git -C "$HOME/unborn" symbolic-ref HEAD refs/heads/feature/main
run "$(in_dir "$HOME/unborn")"
check [ "$raw" = "📁 ~/unborn 🌱 feature/main" ]
report "ブランチがmainとmaster以外なら色を付けない" "$ok"
git -C "$HOME/unborn" symbolic-ref HEAD refs/heads/main

declare -a seen=()
for mode in NORMAL INSERT VISUAL; do
	run "{\"vim\":{\"mode\":\"$mode\"}}"
	color=${raw%%✏️*}
	check [ -n "$color" -a "$plain" = "✏️ $mode" ]
	report "vimの${mode}モードは色を付けて表示する" "$ok"
	seen+=("$color")
done
check [ "${seen[0]}" != "${seen[1]}" -a "${seen[1]}" != "${seen[2]}" -a "${seen[0]}" != "${seen[2]}" ]
report "NORMAL、INSERT、VISUALは別々の色にする" "$ok"

run '{"vim":{"mode":"VISUAL LINE"}}'
check [ "${raw%%✏️*}" = "${seen[2]}" ]
report "VISUAL LINEはVISUALと同じ色にする" "$ok"

run "$(in_dir "$HOME/plain")"
check [ "$status:$plain" = "0:📁 ~/plain" ]
report "Gitの管理外ではブランチを省略する" "$ok"

run "$(in_dir "$HOME/detached")"
check [ "$plain" = "📁 ~/detached 🌱 $(git -C "$HOME/detached" rev-parse --short HEAD)" ]
report "detached HEADでは短縮コミットIDを表示する" "$ok"

run "$(in_dir "$HOME/unborn")"
check [ "$plain" = "📁 ~/unborn 🌱 main" ]
report "コミットがなくてもブランチを表示する" "$ok"

run "$(in_dir "$HOME/my repo")"
check [ "$plain" = "📁 ~/my repo" ]
report "空白を含むパスをそのまま表示する" "$ok"

run "$(in_dir "$HOME-other")"
check [ "$plain" = "📁 $HOME-other" ]
report "HOMEと前方一致するだけのパスは置き換えない" "$ok"

run '{"workspace":{"current_dir":"/x\u001b[2J\ny"}}'
check [ "$raw" = "📁 /x[2Jy" ]
report "パスの制御文字は取り除いて表示する" "$ok"

echo "pass: $pass, fail: $failed"
[[ "$failed" -eq 0 ]]
