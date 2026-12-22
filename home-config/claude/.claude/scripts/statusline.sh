#!/bin/bash
set -uo pipefail

IFS=$'\x1f' read -r vim_mode dir model < <(
	jq -r '[.vim.mode, .workspace.current_dir, .model.display_name]
		| map(. // "" | tostring | gsub("[\u0000-\u001f\u007f]"; ""))
		| join("\u001f")'
)

blue=$'\033[34m'
green=$'\033[32m'
magenta=$'\033[35m'
reset_color=$'\033[0m'

print_line() {
	local text="$1" color="${2:-}"
	[[ -z "$text" ]] || printf '%s\n' "$color$text${color:+$reset_color}"
}

branch_of() {
	local name
	name=$(git -C "$1" branch --show-current 2>/dev/null) || return 0
	[[ -n "$name" ]] || name=$(git -C "$1" rev-parse --short HEAD 2>/dev/null)
	printf '%s' "$name"
}

if [[ -n "${vim_mode:-}" ]]; then
	case "$vim_mode" in
	NORMAL) mode_color="$blue" ;;
	INSERT) mode_color="$green" ;;
	VISUAL*) mode_color="$magenta" ;;
	*) mode_color="" ;;
	esac
	print_line "✏️ $vim_mode" "$mode_color"
fi

if [[ -n "${dir:-}" ]]; then
	case "$dir" in
	"$HOME" | "$HOME"/*) location="📁 ~${dir#"$HOME"}" ;;
	*) location="📁 $dir" ;;
	esac
	branch=$(branch_of "$dir")
	case "$branch" in
	main | master) location+=" ${blue}🌱 $branch$reset_color" ;;
	?*) location+=" 🌱 $branch" ;;
	esac
	print_line "$location"
fi

print_line "${model:+🤖 $model}"
