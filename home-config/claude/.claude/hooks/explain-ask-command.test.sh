#!/bin/bash
# explain-ask-command.test.sh — explain-ask-command.sh の振る舞いを確認するテスト。
#
# 使い方: bash explain-ask-command.test.sh
# jq が PATH にある環境で実行する。
set -uo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
hook="$script_dir/explain-ask-command.sh"

work=$(mktemp -d -p /tmp explain-ask-command-test.XXXXXX)
trap 'rm -rf -- "$work"' EXIT

mkdir -p "$work/bin" "$work/home/.claude"
cat >"$work/home/.claude/settings.json" <<'JSON'
{"permissions": {"ask": [
  "Bash(rm -rf*)", "Bash(*git*push*)", "Bash(git -C * config*)", "Bash(python3 *)", "Edit(~/.gitconfig)"
]}}
JSON
cat >"$work/bin/claude" <<'FAKE'
#!/bin/bash
cat >"$FAKE_DIR/stdin"
case "$(cat -- "$FAKE_DIR/mode" 2>/dev/null)" in
fail) echo "partial"; exit 1 ;;
slow) exec sleep 5 ;;
empty) exit 0 ;;
*) printf '1. first\n2. second\n' ;;
esac
FAKE
chmod +x "$work/bin/claude"
export PATH="$work/bin:$PATH" HOME="$work/home" FAKE_DIR="$work" EXPLAIN_ASK_TIMEOUT_SECONDS=1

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
	rm -f -- "$work/stdin"
	output=$(jq -n --arg tool "$1" --arg command "$2" '{tool_name: $tool, tool_input: {command: $command}}' | "$hook")
	status=$?
}

expect_explained() {
	local ok=true
	echo ok >"$work/mode"
	run_hook Bash "$2"
	[[ $status -eq 0 ]] || ok=false
	[[ "$(jq -r '.hookSpecificOutput.permissionDecision' <<<"$output")" == ask ]] || ok=false
	[[ "$(jq -r '.hookSpecificOutput.updatedInput.description' <<<"$output")" == *$'1. first\n2. second' ]] || ok=false
	[[ "$(jq -r '.hookSpecificOutput.updatedInput.command' <<<"$output")" == "$2" ]] || ok=false
	[[ "$(cat -- "$work/stdin")" == "$2" ]] || ok=false
	report "$1" "$ok"
}

expect_silent() {
	local ok=true
	echo ok >"$work/mode"
	run_hook "$2" "$3"
	[[ $status -eq 0 && -z "$output" && ! -e "$work/stdin" ]] || ok=false
	report "$1" "$ok"
}

expect_no_explanation() {
	local ok=true
	echo "$2" >"$work/mode"
	run_hook Bash "rm -rf dist"
	[[ $status -eq 0 && -z "$output" ]] || ok=false
	report "$1" "$ok"
}

expect_explained "askルールに一致するコマンドでは、askと説明が返る" "rm -rf dist"
expect_explained "パイプの途中が一致するコマンドでも、説明が返る" "find . -name '*.o' | rm -rf dist"
expect_explained "&&の後ろが一致するコマンドでも、説明が返る" "cd build && rm -rf dist"
expect_explained "2行目が一致するコマンドでも、説明が返る" $'cd build\nrm -rf dist'
expect_explained "forループの本体が一致するコマンドでも、説明が返る" 'for d in a b; do rm -rf "$d"; done'
expect_explained "途中にワイルドカードがあるルールでも、説明が返る" "git -C repo config user.name x"
expect_explained "末尾が空白と*のルールは、引数のないコマンドにも一致する" "python3"

echo ok >"$work/mode"
output=$(jq -n '{tool_name: "Bash", tool_input: {command: "rm -rf dist", timeout: 5000, run_in_background: true}}' | "$hook")
report "コマンドの実行に使う他の入力は、変わらない" \
	"$(jq '.hookSpecificOutput.updatedInput | .timeout == 5000 and .run_in_background == true' <<<"$output")"

run_hook Bash "cd build && rm -rf dist | git -C repo config user.name x"
report "一致した段は、モデルの説明より前にすべて表示される" \
	"$(jq '.hookSpecificOutput.updatedInput.description | startswith("⚠ 確認対象: rm -rf dist\n⚠ 確認対象: git -C repo config user.name x\n実行内容(Haikuによる未検証の説明):\n")' <<<"$output")"

expect_silent "一致しないコマンドでは、何も出力せずclaudeも呼ばない" Bash "ls -la | grep a"
expect_silent "クォート内の区切り文字の後ろにある文字列には、反応しない" Bash 'echo "a; rm -rf dist"'
expect_silent "クォート内の改行の後ろにある文字列には、反応しない" Bash $'echo "a\nrm -rf dist"'
expect_silent "ヒアドキュメントの本文には、反応しない" Bash $'tee notes <<EOF\nrm -rf dist\nEOF'
expect_silent "別々の段にある語を組み合わせて一致させない" Bash "git log | grep push"
expect_silent "Bash以外のツールでは、何も出力しない" Edit "rm -rf dist"

expect_no_explanation "claudeが失敗するときは、何も出力せず終了コード0になる" fail
expect_no_explanation "claudeが時間切れのときは、何も出力せず終了コード0になる" slow
expect_no_explanation "claudeの応答が空のときは、何も出力せず終了コード0になる" empty

echo
echo "pass=$pass failed=$failed"
[[ $failed -eq 0 ]]
