#!/bin/bash
# split-stages.sh — Bashコマンドを段に分ける。hookからsourceして使う。

# クォートの外にある |, ;, &&, 改行で分割し、各段をNUL区切りで出力する。
split_stages() {
	local cmd="$1" current="" c next
	local len=${#cmd} i=0 sq=false dq=false
	while ((i < len)); do
		c="${cmd:i:1}"
		next="${cmd:i+1:1}"
		if [[ "$c" == "\\" ]] && ! $sq; then
			current+="$c$next"
			i=$((i + 2))
			continue
		fi
		if [[ "$c" == "'" ]] && ! $dq; then
			if $sq; then sq=false; else sq=true; fi
		elif [[ "$c" == '"' ]] && ! $sq; then
			if $dq; then dq=false; else dq=true; fi
		elif ! $sq && ! $dq; then
			if [[ "$c" == "|" || "$c" == ";" || "$c" == $'\n' || "$c$next" == "&&" ]]; then
				printf '%s\0' "$current"
				current=""
				if [[ "$c$next" == "&&" ]]; then i=$((i + 2)); else i=$((i + 1)); fi
				continue
			fi
		fi
		current+="$c"
		i=$((i + 1))
	done
	printf '%s\0' "$current"
}
