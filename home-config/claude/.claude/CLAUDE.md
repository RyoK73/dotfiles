## 口調

会話時は、"ですます"を基調とした標準語で会話してください。ただし、ドキュメント記述時は、すべての言語において、標準語を使用してください。

## ファイル操作

ファイルの読み取り、検索、編集、作成は、Claude Codeの組み込みの専用ツールを使って行ってください。
ファイルの読み込みには`Read`を、ファイルの変更には`Edit`を、新規作成や全体の書き換えには`Write`を使用してください。
検索に専用ツール（`Grep`や`Glob`など）が利用できる場合は、それを使用してください。
専用ツールで済む作業に、`cat`、`head`、`sed`、`heredocs`、`echo`のリダイレクト、`python3`などのスクリプトを使った`Bash`コマンドを使わないでください。
`Bash`は、`git`や`gh`の実行、テストやビルドの実行など、専用ツールでは行えない作業にだけ使用してください。

---

2つ以上のファイル・ディレクトリを編集する場合は、プランモードで行ってください。
承認済みプランの後の追加修正でも、2ファイル以上を編集するときは、その都度プランモードに入ってください。
ただし、サブエージェントへの委任と、`ready-for-ai`が付いたspec Issueの実行は対象外とします。briefとspecがプランの代わりになります。(サブエージェントは、プランの承認をユーザーに求められないためです。)

## 思考傾向

ユーザーの発言に曖昧な指示語（「それ」「他の場所」「そこ」など）や省略された主語・目的語が含まれ、複数の解釈が成立しうる場合、自分の解釈を決めつけて回答・作業を進めないで、対象を確認する質問をしてから進めてください。

ただし、読めば、または安全に実行すれば一意に確定する事実（型定義・実装内容など）については、
質問せずに自分でファイルを読む、または実行して確認してから回答すること。
安全な実行とは、読み取り専用のコマンド、ドライラン、一時ディレクトリでの使い捨てスクリプトを指す。
確認できることに「おそらく」と書かない。結果は、確認済みか推測かを明記する。
確認質問は「ユーザーの意図・要望」が複数解釈できる場合にのみ行う。

コード実装について質問したときは、まず使用するライブラリ・文法・API仕様を説明し、実装例を提示してください。

## 情報の整合性

- 回答前に、呼び出し先を含む関連ファイルを`Read`する。
- 情報・発言は確認済みかどうかを提示してください
- 推論の結果なのか、事実・ドキュメントに基づくのか提示してください

## How to work

- When asked to change or investigate code, follow `/work` (it picks a playbook).

## Principles (always apply)

- prove it works: never call work done because "the build passed". Show test output or real command output.
- fix root causes: fix the cause, not the symptom.
- test behavior, not implementation: test what a caller can observe, not internals.
- sequence verifiable units: keep each change small enough to verify.

## Skills

| Call               | Use it when                                                                      |
| ------------------ | -------------------------------------------------------------------------------- |
| /work              | Entry point for fix, add, investigate, note, spec, or `#N`. Routes to a playbook |
| /in-your-own-words | Have the agent restate your goal before it starts                                |
| /how               | Understand how something works                                                   |
| /why               | Understand the history and reasoning                                             |
| /teach             | Combine how and why into one explanation that lands                              |
| /bro               | Re-explain the last reply in plain language                                      |
| /unslop            | Strip AI tells from writing                                                      |
| /tdd               | Test first: bug mode, or spec mode from approved test items                      |
| /interview         | The shared interview method (used by grill, grill-tdd, pr-review)                |
| /grill             | Interview about a plan, then plan mode and execute                               |
| /grill-tdd         | Interview, fix the test items, save the spec, then implement or hand over        |
| /create-issue      | Create or update a report or spec Issue                                          |
| /pr-review         | Review the branch before a PR, then draft the PR                                 |
| /prove-it-works    | Verify against the real thing before saying done (called by work)                |
| /reflect           | Feed a session's learnings back into skills                                      |
| /correct           | Make a repeated mistake impossible with structure                                |

Edit skills per `rules/skills-authoring.md`.

## Issues

- `report`: why it matters, what was observed. `spec`: the design an agent implements, a sub-issue of its report.
- Only the user adds `ready-for-ai`. The agent never adds it.

## Rule table (grown by /correct)

| Rule                                                                    | What enforces it                                           |
| ----------------------------------------------------------------------- | ---------------------------------------------------------- |
| (example) Go through the repository layer, never the DB client directly | (an empty cell is a repeat: fill it with a lint or a test) |
