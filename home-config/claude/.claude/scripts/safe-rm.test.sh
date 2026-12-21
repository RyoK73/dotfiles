#!/bin/bash
# safe-rm.test.sh — safe-rm の振る舞いを確認するテスト。
#
# 使い方: bash safe-rm.test.sh
# リポジトリと「リポジトリの外」の作業場所は、/tmp の外（$HOME 直下）に作る。
# /tmp は削除を許可する場所なので、外の場所には使えない。
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
safe_rm="$script_dir/safe-rm"

work=$(mktemp -d -p "$HOME" .safe-rm-test.XXXXXX)
tmp_area=$(mktemp -d -p /tmp safe-rm-test.XXXXXX)
trap 'rm -rf -- "$work" "$tmp_area"' EXIT

repo="$work/repo"
outside="$work/outside"
mkdir -p "$repo" "$outside"
git -C "$repo" init -q
git -C "$repo" remote add origin https://example.invalid/safe-rm-test.git

pass=0
failed=0

# check <テスト名> <期待する終了コードの種類: ok|ng> <残るべきパス>... を受けて、直前の run の結果を判定する。
report() {
	local name="$1" ok="$2"
	if [[ "$ok" == true ]]; then
		echo "ok   - $name"
		pass=$((pass + 1))
	else
		echo "FAIL - $name"
		failed=$((failed + 1))
	fi
}

# run_in <dir> <args...> は、dir で safe-rm を実行して、終了コードを status に入れる。
run_in() {
	local dir="$1"
	shift
	(cd "$dir" && "$safe_rm" "$@") >/dev/null 2>&1
	status=$?
}

expect_deleted() {
	local name="$1" dir="$2"
	shift 2
	run_in "$dir" "$@"
	local ok=true
	[[ $status -eq 0 ]] || ok=false
	report "$name" "$ok"
}

expect_rejected_and_kept() {
	local name="$1" dir="$2" kept="$3"
	shift 3
	run_in "$dir" "$@"
	local ok=true
	[[ $status -ne 0 ]] || ok=false
	[[ -e "$kept" || -L "$kept" ]] || ok=false
	report "$name" "$ok"
}

assert_gone() {
	local name="$1" path="$2"
	local ok=true
	[[ ! -e "$path" && ! -L "$path" ]] || ok=false
	report "$name" "$ok"
}

# 一時ディレクトリ配下のファイルを渡すと、削除される。
touch "$tmp_area/a.txt"
expect_deleted "一時ディレクトリ配下のファイルを渡すと、終了コード0で削除される" "$repo" "$tmp_area/a.txt"
assert_gone "一時ディレクトリ配下のファイルを渡すと、ファイルが残らない" "$tmp_area/a.txt"

# リポジトリ内の未commitのファイルを渡すと、削除される。
echo draft >"$repo/untracked.txt"
expect_deleted "リポジトリ内の未commitのファイルを渡すと、終了コード0で削除される" "$repo" "untracked.txt"
assert_gone "リポジトリ内の未commitのファイルを渡すと、ファイルが残らない" "$repo/untracked.txt"

# リポジトリ内のディレクトリを渡すと、中身ごと削除される。
mkdir -p "$repo/build/sub"
touch "$repo/build/sub/x.o"
expect_deleted "リポジトリ内のディレクトリを渡すと、終了コード0で削除される" "$repo" "build/"
assert_gone "リポジトリ内のディレクトリを渡すと、中身ごと残らない" "$repo/build"

# リポジトリの外を指すパスを渡すと、拒否される。
touch "$outside/keep.txt"
expect_rejected_and_kept "リポジトリの外のパスを渡すと、拒否されて対象が残る" "$repo" "$outside/keep.txt" "$outside/keep.txt"
expect_rejected_and_kept ".. を使ってリポジトリの外を指すパスを渡すと、拒否されて対象が残る" "$repo" "$outside/keep.txt" "../outside/keep.txt"
mkdir -p "$repo/sub"
expect_rejected_and_kept "途中に .. を挟んでリポジトリの外を指すパスを渡すと、拒否されて対象が残る" "$repo" "$outside/keep.txt" "sub/../../outside/keep.txt"

# .git を渡すと、拒否される。
expect_rejected_and_kept ".git ディレクトリを渡すと、拒否されて対象が残る" "$repo" "$repo/.git" ".git"
expect_rejected_and_kept ".git の中のファイルを渡すと、拒否されて対象が残る" "$repo" "$repo/.git/HEAD" ".git/HEAD"

# ルート自体や . を渡すと、拒否される。
expect_rejected_and_kept "リポジトリのルート自体を絶対パスで渡すと、拒否されて対象が残る" "$repo" "$repo" "$repo"
expect_rejected_and_kept "カレントディレクトリ . を渡すと、拒否されて対象が残る" "$repo" "$repo" "."
expect_rejected_and_kept "/tmp 自体を渡すと、拒否されて対象が残る" "$repo" "/tmp" "/tmp"

# シンボリックリンクは、リンクだけが削除される。
ln -s "$outside/keep.txt" "$repo/link"
expect_deleted "リポジトリの外を指すシンボリックリンクを渡すと、終了コード0で削除される" "$repo" "link"
assert_gone "リポジトリの外を指すシンボリックリンクを渡すと、リンクが残らない" "$repo/link"
report "リポジトリの外を指すシンボリックリンクを渡しても、リンク先は残る" "$([[ -e "$outside/keep.txt" ]] && echo true || echo false)"

# 複数の引数のうち1つが拒否対象なら、他の引数も削除されない。
touch "$repo/ok.txt"
expect_rejected_and_kept "拒否対象を含む複数の引数を渡すと、許可される引数も削除されない" "$repo" "$repo/ok.txt" "ok.txt" "$outside/keep.txt"

# リポジトリの外では、一時ディレクトリだけが削除できる。
touch "$tmp_area/b.txt"
expect_deleted "リポジトリの外から実行しても、一時ディレクトリ配下のファイルは削除される" "$outside" "$tmp_area/b.txt"
expect_rejected_and_kept "リポジトリの外から実行すると、リポジトリ内のファイルは拒否されて残る" "$outside" "$repo/ok.txt" "$repo/ok.txt"

# origin のないリポジトリは、リポジトリとして扱われない。
noremote="$work/noremote"
mkdir -p "$noremote"
git -C "$noremote" init -q
touch "$noremote/a.txt"
expect_rejected_and_kept "origin のない git init 直後の場所では、中のファイルを渡すと拒否されて対象が残る" "$noremote" "$noremote/a.txt" "a.txt"
touch "$tmp_area/c.txt"
expect_deleted "origin のない場所から実行しても、一時ディレクトリ配下のファイルは削除される" "$noremote" "$tmp_area/c.txt"

# $HOME を含む場所がルートのリポジトリは、リポジトリとして扱われない。
fakehome="$work/fakehome"
mkdir -p "$fakehome/proj"
git -C "$work" init -q
git -C "$work" remote add origin https://example.invalid/safe-rm-parent.git
touch "$fakehome/proj/b.txt"
(cd "$fakehome/proj" && HOME="$fakehome" "$safe_rm" b.txt) >/dev/null 2>&1
report "\$HOME がルートの配下にあるリポジトリでは、中のファイルを渡すと拒否されて対象が残る" "$([[ $? -ne 0 && -e "$fakehome/proj/b.txt" ]] && echo true || echo false)"

# 使い方の誤りは、失敗する。
run_in "$repo"
report "引数なしで実行すると、失敗する" "$([[ $status -ne 0 ]] && echo true || echo false)"
run_in "$repo" "-rf" "ok.txt"
report "- で始まる引数を渡すと、失敗して対象が残る" "$([[ $status -ne 0 && -e "$repo/ok.txt" ]] && echo true || echo false)"
run_in "$repo" ""
report "空の引数を渡すと、失敗する" "$([[ $status -ne 0 ]] && echo true || echo false)"

echo
echo "pass=$pass failed=$failed"
[[ $failed -eq 0 ]]
