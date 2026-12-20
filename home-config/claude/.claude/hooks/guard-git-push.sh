#!/bin/bash
# guard-git-push.sh — PreToolUse hook for Claude Code
#
# git push を fail-closed で判定する。
# 安全と確認できた push だけ allow にし、それ以外の push はすべて ask にする。
# git push を含まないコマンドは何も出力せず、従来の判定に任せる。
#
# settings.json には push のルールを置かない。
# hook の allow は ask ルールを上書きできないため、allow と ask をこの hook だけで決める。
#
# allow にする条件（すべて満たす場合のみ）:
# - コマンド全体が、安全な文字だけでできた `git [-C path] push ...` の1つだけ
# - push のオプションが許可リストの中にある（強制push、--receive-pack、--exec、--repo などは対象外）
# - リモートが `git remote` に登録された名前である（URL、パス、ext:: は対象外）
# - refspec が +、: で始まらず、デフォルトブランチを指さない
# - refspec が省略または HEAD のとき、現在のブランチがデフォルトブランチではない
set -uo pipefail

input=$(cat)

tool_name=$(echo "$input" | jq -r '.tool_name')
command_str=$(echo "$input" | jq -r '.tool_input.command // empty')
cwd=$(echo "$input" | jq -r '.cwd // empty')

if [[ "$tool_name" != "Bash" || -z "$command_str" ]]; then
	exit 0
fi

# git push を含まないコマンドは対象外にする。
if [[ "$command_str" != *git*push* ]]; then
	exit 0
fi

[[ -z "$cwd" ]] && cwd="$PWD"

decide() {
	jq -n --arg decision "$1" --arg reason "$2" '{
    hookSpecificOutput: {
      hookEventName: "PreToolUse",
      permissionDecision: $decision,
      permissionDecisionReason: $reason
    }
  }'
	exit 0
}

ask() { decide ask "git push: $1"; }
allow() { decide allow "git push: $1"; }

# is_default_branch は、引数のブランチ名がデフォルトブランチかを返す。
# main と master は常に含め、origin/HEAD が指すブランチも含める。
is_default_branch() {
	local branch="$1" dir="$2" remote_head
	[[ "$branch" == "main" || "$branch" == "master" ]] && return 0
	remote_head=$(git -C "$dir" symbolic-ref --short -q refs/remotes/origin/HEAD 2>/dev/null || true)
	remote_head="${remote_head#origin/}"
	[[ -n "$remote_head" && "$branch" == "$remote_head" ]] && return 0
	return 1
}

# check_current_branch は、現在のブランチが特定できない、またはデフォルトブランチなら ask する。
check_current_branch() {
	local dir="$1" current
	current=$(git -C "$dir" symbolic-ref --short -q HEAD 2>/dev/null || true)
	if [[ -z "$current" ]]; then
		ask "現在のブランチを特定できません (detached HEAD かgit管理外)"
	fi
	if is_default_branch "$current" "$dir"; then
		ask "デフォルトブランチ ($current) への push です"
	fi
}

# 2>&1 のようなリダイレクトは、判定の前に取り除く。
sanitized=$(printf '%s' "$command_str" | sed -E 's/[[:space:]]+[0-9]*>&[0-9]+//g')
sanitized="${sanitized%"${sanitized##*[![:space:]]}"}"

# has_push_stage は、区切り (| ; & 改行) で分けたステージのどれかが git push かを返す。
has_push_stage() {
	local stage t j
	local -a words
	while IFS= read -r stage; do
		read -ra words <<<"$stage"
		j=0
		while ((j < ${#words[@]})) && [[ "${words[j]}" =~ ^[A-Za-z_][A-Za-z0-9_]*= ]]; do
			j=$((j + 1))
		done
		[[ "${words[j]:-}" == "git" ]] || continue
		for t in "${words[@]:j+1}"; do
			[[ "$t" == "push" ]] && return 0
		done
	done < <(printf '%s\n' "$1" | tr '|;&' '\n\n\n')
	return 1
}

# 連結された git push は、確認ではなく拒否にする。
# 拒否の理由は Claude に返るので、単体のコマンドとして実行し直せる。
if [[ "$sanitized" == *[\|\;\&]* || "$sanitized" == *$'\n'* ]]; then
	if has_push_stage "$sanitized"; then
		decide deny "git push は他のコマンドと連結せず、単体のコマンドとして実行してください。例: git commit と git push を、別々の Bash 呼び出しに分けます。"
	fi
fi

# 安全な文字だけでできた1コマンドに限る。連結、置換、クォート、変数展開は ask にする。
if [[ ! "$sanitized" =~ ^[A-Za-z0-9_./:@+=,%#\ -]+$ ]]; then
	ask "連結、クォート、変数展開などを含むため、安全と確認できません"
fi

read -ra tok <<<"$sanitized"
n=${#tok[@]}
i=0

if [[ "${tok[0]}" != "git" ]]; then
	ask "git で始まる単一のコマンドではありません"
fi
i=1

# git のグローバルオプションは -C <path> だけを許可する。
dir="$cwd"
while ((i < n)) && [[ "${tok[i]}" == -* ]]; do
	if [[ "${tok[i]}" == "-C" && -n "${tok[i + 1]:-}" ]]; then
		dir="${tok[i + 1]}"
		[[ "$dir" != /* ]] && dir="$cwd/$dir"
		i=$((i + 2))
	else
		ask "git のグローバルオプション (${tok[i]}) は許可リストにありません"
	fi
done

if [[ "${tok[i]:-}" != "push" ]]; then
	ask "git push ではありません"
fi
i=$((i + 1))

# push のオプションを許可リストで検査し、位置引数を集める。
positional=()
while ((i < n)); do
	arg="${tok[i]}"
	case "$arg" in
	-u | --set-upstream | -n | --dry-run | -v | --verbose | -q | --quiet | --tags | --follow-tags | --no-verify)
		;;
	-[unvq][unvq]*)
		if [[ ! "$arg" =~ ^-[unvq]+$ ]]; then
			ask "オプション ($arg) は許可リストにありません"
		fi
		;;
	-o | --push-option)
		i=$((i + 1))
		;;
	--push-option=*) ;;
	-*)
		ask "オプション ($arg) は許可リストにありません"
		;;
	*)
		positional+=("$arg")
		;;
	esac
	i=$((i + 1))
done

# 先頭の位置引数はリモート名で、登録済みの名前だけを許可する。
if ((${#positional[@]} >= 1)); then
	if ! git -C "$dir" remote 2>/dev/null | grep -qxF -- "${positional[0]}"; then
		ask "リモート (${positional[0]}) が登録済みの名前ではありません"
	fi
fi

# refspec を検査する。省略または HEAD のときは、現在のブランチで判定する。
check_current=false
if ((${#positional[@]} <= 1)); then
	check_current=true
else
	for refspec in "${positional[@]:1}"; do
		if [[ "$refspec" == +* ]]; then
			ask "強制push (+refspec) です"
		fi
		if [[ "$refspec" == :* ]]; then
			ask "リモートブランチの削除です"
		fi
		dst="${refspec##*:}"
		dst="${dst#refs/heads/}"
		# git は heads/main などの短縮形を refs/heads/main に解決する。
		# 正規の形以外は、別名やブランチ以外の参照とみなして ask にする。
		case "$dst" in
		refs/* | heads/* | tags/* | remotes/*)
			ask "宛先 ($dst) が正規のブランチ名ではありません"
			;;
		esac
		if [[ "$dst" == "HEAD" || "$dst" == "@" ]]; then
			check_current=true
		elif is_default_branch "$dst" "$dir"; then
			ask "デフォルトブランチ ($dst) への push です"
		fi
	done
fi

if $check_current; then
	check_current_branch "$dir"
fi

allow "デフォルトブランチ以外への通常の push です"
