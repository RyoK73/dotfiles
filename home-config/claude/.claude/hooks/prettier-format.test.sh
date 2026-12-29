#!/bin/bash
# prettier-format.test.sh — prettier-format.sh の振る舞いを確認するテスト。
#
# 使い方: bash prettier-format.test.sh
# prettier と jq が PATH にある環境で実行する。
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
hook="$script_dir/prettier-format.sh"

work=$(mktemp -d -p /tmp prettier-format-test.XXXXXX)
trap 'rm -rf -- "$work"' EXIT

unformatted_ts='const  a = {b:1}'
formatted_ts='const a = { b: 1 };'
unformatted_md='*  item'
formatted_md='- item'

# テスト結果をこのマシンのmiseの設定に左右されないように、miseを差し替える。
mkdir -p "$work/bin"
cat >"$work/bin/mise" <<'FAKE'
#!/bin/bash
dir=$PWD
while [[ "$dir" != / && ! -f "$dir/fake-mise" ]]; do dir=$(dirname -- "$dir"); done
state=$(cat -- "$dir/fake-mise" 2>/dev/null)
case "$1" in
ls)
	case "$state" in
	installed) echo '{"npm:prettier": [{"installed": true}]}' ;;
	missing) echo '{"npm:prettier": [{"installed": false}]}' ;;
	broken) exit 1 ;;
	*) echo '{}' ;;
	esac
	;;
which) echo "$dir/mise-prettier" ;;
esac
FAKE
chmod +x "$work/bin/mise"
export PATH="$work/bin:$PATH"

make_fake_prettier() {
	mkdir -p "$(dirname -- "$1")"
	cat >"$1" <<FAKE
#!/bin/bash
[[ "\$1" == --find-config-path ]] && exit 0
echo "$2" >"\${!#}"
FAKE
	chmod +x "$1"
}

pass=0
failed=0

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

run_hook() {
	stderr=$(jq -n --arg path "$1" '{tool_name: "Edit", tool_input: {file_path: $path}}' | "$hook" 2>&1 >/dev/null)
	status=$?
}

expect_content() {
	local name="$1" file="$2" content="$3" expected="$4" ok=true
	mkdir -p "$(dirname -- "$file")"
	printf '%s\n' "$content" >"$file"
	run_hook "$file"
	[[ $status -eq 0 ]] || ok=false
	[[ "$(cat -- "$file")" == "$expected" ]] || ok=false
	report "$name" "$ok"
}

project="$work/project"
mkdir -p "$project"
git -C "$project" init -q
echo '{}' >"$project/.prettierrc"
echo 'ignored.ts' >"$project/.prettierignore"

expect_content "prettierの設定があるプロジェクトでは、TypeScriptが整形される" \
	"$project/a.ts" "$unformatted_ts" "$formatted_ts"
expect_content "prettierの設定があるプロジェクトでは、Markdownが整形される" \
	"$project/a.md" "$unformatted_md" "$formatted_md"
expect_content "パスに空白が含まれていても、整形される" \
	"$project/with space/a b.ts" "$unformatted_ts" "$formatted_ts"
expect_content "ルートの.prettierignoreに書いたファイルは、下の階層でも変わらない" \
	"$project/sub/ignored.ts" "$unformatted_ts" "$unformatted_ts"
expect_content "prettierが対応しない拡張子のファイルは、変わらない" \
	"$project/a.unknownext" "$unformatted_ts" "$unformatted_ts"

keyed="$work/keyed"
mkdir -p "$keyed"
echo '{"prettier": {}}' >"$keyed/package.json"
expect_content "package.jsonにprettierキーがあるプロジェクトでは、整形される" \
	"$keyed/a.ts" "$unformatted_ts" "$formatted_ts"

plain="$work/plain"
mkdir -p "$plain"
printf 'root = true\n' >"$plain/.editorconfig"
expect_content "prettierの設定がないプロジェクトでは、ファイルが変わらない" \
	"$plain/a.ts" "$unformatted_ts" "$unformatted_ts"

new_project() {
	mkdir -p "$work/$1"
	echo '{}' >"$work/$1/.prettierrc"
	echo "$2" >"$work/$1/package.json"
}

declared='{"devDependencies": {"prettier": "3.0.0"}}'

new_project local "$declared"
make_fake_prettier "$work/local/node_modules/.bin/prettier" "local prettier"
echo installed >"$work/local/fake-mise"
make_fake_prettier "$work/local/mise-prettier" "mise prettier"
expect_content "package.jsonの依存にprettierがあるプロジェクトでは、miseの指定よりもnode_modulesのprettierが使われる" \
	"$work/local/src/a.ts" "$unformatted_ts" "local prettier"

new_project uninstalled "$declared"
expect_content "package.jsonの依存にあるprettierが未インストールのときは、ファイルが変わらない" \
	"$work/uninstalled/a.ts" "$unformatted_ts" "$unformatted_ts"

new_project undeclared '{}'
make_fake_prettier "$work/undeclared/node_modules/.bin/prettier" "local prettier"
expect_content "package.jsonの依存にprettierがないプロジェクトでは、node_modulesのprettierは使われない" \
	"$work/undeclared/a.ts" "$unformatted_ts" "$formatted_ts"

new_project mise '{}'
echo installed >"$work/mise/fake-mise"
make_fake_prettier "$work/mise/mise-prettier" "mise prettier"
expect_content "miseでprettierを指定したプロジェクトでは、miseのprettierが使われる" \
	"$work/mise/a.ts" "$unformatted_ts" "mise prettier"

new_project mise-missing '{}'
echo missing >"$work/mise-missing/fake-mise"
expect_content "miseで指定したprettierが未インストールのときは、ファイルが変わらない" \
	"$work/mise-missing/a.ts" "$unformatted_ts" "$unformatted_ts"

new_project mise-broken '{}'
echo broken >"$work/mise-broken/fake-mise"
expect_content "miseの設定を読み込めないときは、ファイルが変わらない" \
	"$work/mise-broken/a.ts" "$unformatted_ts" "$unformatted_ts"

printf 'const = ;\n' >"$project/broken.ts"
run_hook "$project/broken.ts"
report "構文エラーのあるファイルでは、終了コード2でエラーが出力される" \
	"$([[ $status -eq 2 && "$stderr" == *broken.ts* ]] && echo true || echo false)"

run_hook "$project/missing.ts"
report "対象のファイルがないときは、終了コード0で何も出力しない" \
	"$([[ $status -eq 0 && -z "$stderr" ]] && echo true || echo false)"

echo
echo "pass=$pass failed=$failed"
[[ $failed -eq 0 ]]
