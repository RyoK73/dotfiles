# カスタムスキル一覧

スキル本体は英語で書かれている。このファイルは、日本語の一覧である。
`disable-model-invocation` が付いたスキルは、ユーザーが `/名前` で呼んだときだけ動く。

## 作業の入口

| スキル             | 引数                         | 説明                                                                                                                                                                                                                                                            |
| ------------------ | ---------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| /work              | [依頼の内容・Issue番号 `#N`] | 変更・調査・メモ・spec作成・spec実行の入口。依頼を分類し、`work/playbooks/` の手順(bug-fix / feature / investigation / issue-draft / issue-run)に従って進める。`ready-for-ai` が付いたspec Issueは、`worker` / `inspector` に委任して実装し、ドラフトPRまで返す |
| /in-your-own-words |                              | 作業の前に、ユーザーの目的を、エージェントに自分の言葉で言い直させる。`disable-model-invocation`                                                                                                                                                                |
| /prove-it-works    |                              | 「完了」と言う前に、実物で確かめる(テスト出力・実コマンドの出力)。`/work` から呼ばれる                                                                                                                                                                          |
| /tdd               |                              | テストを先に書く。bugモード(バグから最小のテストを作る)と、specモード(承認済みのテスト項目をそのままテストにする)がある。`disable-model-invocation`                                                                                                             |

## 壁打ち・設計

| スキル       | 引数                                           | 説明                                                                                                                                                                                                                                                                                                                                                                                                           |
| ------------ | ---------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| /interview   |                                                | 一度に一つずつ質問し、呼び出し元の対象が決まるまで聞く共通の手順。`/grill` `/grill-tdd` `/pr-review` `/herdr-start` から呼ばれる。`disable-model-invocation`                                                                                                                                                                                                                                                   |
| /grill       | [壁打ちしたい計画・やりたいこと]               | `/interview` で壁打ちし、確認した決定事項をもとに、プランモードでプランを作って実行する。コード以外(設定・ドキュメント・構成の見直し)にも使う。alias `cct` からも起動できる                                                                                                                                                                                                                                    |
| /grill-tdd   | [実装したい機能・briefのパス]                  | `/interview` で設計を決め、リスクの高い部分のテスト項目(仕様)を確定し、`create-issue/templates/spec.md` の書式で保存する。保存先は、Issue(specの親reportがあるとき)か、`<repo>.worktree/grill-me/`。その後、claudeが実装する(`/tdd` のspecモード)か、自力で実装するか、specで止めるかを選べる                                                                                                                  |
| /herdr-start | [実装したい機能の説明・spec Issue番号(省略可)] | 機能ごとにherdrのworktree workspaceを作り、新workspaceでClaude Codeを起動する。通常は `/grill-tdd`、`ready-for-ai` が付いたspec Issueなら `/work #N` で起動する。現状のコードを読んで事実を確認し、`/interview` でブランチの範囲を決め、ブランチ名の承認、briefを現状／意図／差分／参照で作るところまでは本スキル。実処理は `~/.claude/herdr/plant.sh`。マージ済みの片付けは `hdc`（`~/.claude/herdr/cut.sh`） |
| /design-md   | [参考UI/サービス名やURL（省略可）]             | Stitch仕様のDESIGN.md生成。コード解析＋参考UI調査＋対話でトークン抽出                                                                                                                                                                                                                                                                                                                                          |

## 開発・レビュー

| スキル        | 引数                                            | 説明                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |
| ------------- | ----------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| /git-commit   | [wip（省略可）]                                 | ステージ済みの変更から `~/.gitmessage` 準拠の英語コミットメッセージ案を作り、確認後にコミット。複数の目的・種類の変更は、基準（単独で成り立つ・revertの単位・Whyとtype）に沿ってコミットを分割する案を作る。`wip` を渡すと作業途中のコミットにする。pushは対象外                                                                                                                                                                                                                                                                                                                                                                                    |
| /pr-review    | [PRタイトルのヒント]                            | 変更の意図・設計を壁打ちし、6観点(セキュリティ・可読性・パフォーマンス・影響範囲・エラーハンドリング・テスト)でレビュー後にPR下書き作成。指摘には根拠（確認済み / 推測）を付ける。レビューの手順は `pr-review/parts/review-diff.md`、レポートの書式は `parts/report-format.md`、PR本文は `parts/pr-draft.md`。レポートは `<repo>.worktree/pr-reviews/{日時}_{branch}.md` にも保存（リポジトリ外）。同じブランチの前回レポートがあれば、未修正の指摘の確認から再開できる。Issueにする指摘は、既存のopen Issueと照合して「新規 / 重複 / 追加 / 更新」を一覧で承認後、`/create-issue` で1件ずつ、案の承認を得て実行。レポートとIssueは日本語、PRは英語 |
| /create-issue | [report \| feature \| spec] [Issueにしたい内容] | GitHub Issueを1件作成・更新。種類は `report`（なぜ重要か・何を観察したか）、`feature`（実装したい機能の要望。設計は未定）、`spec`（エージェントが実装する設計。reportまたはfeatureのsub-issue）。既存のopen Issueと照合し、新規 / 重複(何もしない) / 追加(コメント) / 更新(本文編集)を選べる。他スキル（`/pr-review` など）から呼ばれた場合も、案の承認は省略しない。`ready-for-ai` は、ユーザーだけが付ける                                                                                                                                                                                                                                        |

## 理解・文章

| スキル             | 引数                 | 説明                                                                                                                                                               |
| ------------------ | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| /how               | [知りたい対象]       | 「Xはどう動くか」、コードの読み解き、置き場所・責務・レイヤーの判断を説明する。`disable-model-invocation`                                                          |
| /why               | [知りたい対象]       | 「なぜこうなっているか」、設計の理由、リグレッション、ポストモーテムを、根拠付きで説明する。`disable-model-invocation`                                             |
| /teach             | [理解したい対象]     | `/how` と `/why` を実行し、1つの分かりやすい説明にまとめる。`disable-model-invocation`                                                                             |
| /bro               |                      | 直前の返答を、専門用語なしの平易な言葉で言い直す。`disable-model-invocation`                                                                                       |
| /unslop            |                      | 文章から、AIらしい癖を取り除く。`disable-model-invocation`                                                                                                         |
| /write-docs-en     |                      | READMEやdocsなど、英語のドキュメントを書く・直すときに、文体の規約(`~/.claude/rules/common/documentation-en.md`)に従わせる。最後に `/unslop` を通す。モデルが自動でも呼ぶ |
| /check-document-en | [チェックしたい英文] | 自分で書いた英文(コミットメッセージ・コードコメント・READMEなど)の文法・自然さをチェック。修正文→追記案→指摘の順で出力。alias `cce` からも起動できる               |

## 改善・設定

| スキル    | 引数                     | 説明                                                                                                                                                                                            |
| --------- | ------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| /reflect  |                          | セッションで得た知見を、既存スキルへの具体的な編集案にして返す。`disable-model-invocation`                                                                                                      |
| /correct  |                          | エージェントが繰り返す間違いを、構造(アーキテクチャ → 型 → lint → テスト、ドキュメントは最後)で起こせなくする。`disable-model-invocation`                                                       |
| /add-rule | [追加したいルールの内容] | 言語・ツールごとのこだわりを、グローバルの `~/.claude/rules/` にpaths付きrulesとして追記。配置先とpathsの決定、既存ルールとの重複・矛盾の検出まで行う。保存先はdotfiles側で、反映にはstowが必要 |

`/omarchy` は Omarchy が提供するスキルで、dotfiles の管理外のため、この一覧では管理しない。

## エージェントとルール

- `~/.claude/agents/worker.md`: ファイルを編集する委任先。`/work` が、briefを渡して起動する。
- `~/.claude/agents/inspector.md`: 読み取り専用の委任先。レビューに使う。
- `~/.claude/rules/common/skills-authoring.md`: スキルを編集するときだけ読み込まれるルール。
- 出典の表示は `~/.claude/NOTICE-pstack.md`(pstack、MIT)。

## スキルの追加・変更・削除

`~/.claude/skills/` 配下に `{スキル名}/SKILL.md` を追加・変更・削除したときは、このファイルのインデックスも更新すること。

各スキルのファイル:

- `~/.claude/skills/work/SKILL.md`（`playbooks/` 付き）
- `~/.claude/skills/in-your-own-words/SKILL.md`
- `~/.claude/skills/prove-it-works/SKILL.md`
- `~/.claude/skills/tdd/SKILL.md`
- `~/.claude/skills/interview/SKILL.md`
- `~/.claude/skills/grill/SKILL.md`
- `~/.claude/skills/grill-tdd/SKILL.md`
- `~/.claude/skills/herdr-start/SKILL.md`
- `~/.claude/skills/design-md/SKILL.md`
- `~/.claude/skills/git-commit/SKILL.md`
- `~/.claude/skills/pr-review/SKILL.md`（`parts/` 付き）
- `~/.claude/skills/create-issue/SKILL.md`（`templates/` 付き）
- `~/.claude/skills/how/SKILL.md`
- `~/.claude/skills/why/SKILL.md`
- `~/.claude/skills/teach/SKILL.md`
- `~/.claude/skills/bro/SKILL.md`
- `~/.claude/skills/unslop/SKILL.md`
- `~/.claude/skills/write-docs-en/SKILL.md`
- `~/.claude/skills/check-document-en/SKILL.md`
- `~/.claude/skills/reflect/SKILL.md`
- `~/.claude/skills/correct/SKILL.md`
- `~/.claude/skills/add-rule/SKILL.md`
