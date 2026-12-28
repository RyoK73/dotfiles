#!/bin/bash
# Issueの運用で使うラベルを、カレントディレクトリのGitHubリポジトリに作る。
# 既存のラベルは、色と説明を上書きする(--force)。
#
# usage (対象のリポジトリ内で実行する): create-labels.sh
set -euo pipefail

create_label() {
	gh label create "$1" --color "$2" --description "$3" --force
}

create_label report d73a4a "観察した問題と、重要である理由"
create_label feature a2eeef "実装したい機能の要望。設計は未定"
create_label spec 0052cc "エージェントが実装する設計"
create_label needs-review fbca04 "エージェントが作成。ユーザーの確認待ち"
create_label reviewed 0e8a16 "ユーザーが確認済み。実装してよい"
