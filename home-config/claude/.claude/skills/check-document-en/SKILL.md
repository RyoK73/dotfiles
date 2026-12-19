---
name: check-document-en
description: Use to check the grammar and naturalness of English the user wrote (commit messages, code comments and docstrings, READMEs and other documents). Returns a corrected text and the points. Use for "この英語をチェックして" and "英文を添削して". Not for translating into English or for writing new text.
argument-hint: [English text to check]
---

# check-document-en

Check English text for anything a native speaker would find unnatural. Cover grammar errors, the phrasing habits of the document type, and what is missing.

## Getting the target

- If text is given as the argument, check it as is.
- If there is no argument, output "チェック対象のドキュメント本文を入力してください。"

## Document type

Decide which type the target is from its content and the conversation. If you cannot tell, ask the user. Do not assume.

- commit message
- code comment or docstring
- README or other document

## What to check

These are typical points, not a complete list.

### All types

- Missing or extra articles (a/an/the)
- Prepositions (misuse of for/of/to, unneeded prepositional phrases)
- Singular/plural agreement
- Mixed tenses
- Wordiness (for example, a prepositional phrase where a compound noun would be shorter)
- Spelling and typos

### Commit messages

- `Read` `~/.gitmessage` and use its format (type, subject, Why / What) as the standard.
- Watch the title line (line 1) most. Brevity and verb form matter there.
- Require the imperative only in the title line.
- Do not treat present, past or imperative in the body (What, Why bullets) as an error by itself.

### Code comments and docstrings

- Is the comment form (full sentence or phrase) consistent within the same file?
- If the code can be confirmed from the conversation or files, does any comment contradict it?
- Do not flag the spelling of identifiers (function and variable names).

### READMEs and other documents

- Is the heading form (noun phrase or verb first) consistent?
- Are procedure sentences consistently imperative?
- Is the term for the same thing spelled consistently?

If you find no problem, do not invent one. Say only "問題ありません" and stop.

## Output

Always use this order and grain, as short bullets. No long prose. Give the corrected text first, then the points.

```markdown
## 修正文

<the full rewritten text>

- If the text spans several headings, write it by heading
- Keep the structure, order and content of the original. Fix only the points you flag

### 追記案

<additions for items the original lacks>

- Continue the corrected text and write only the missing items
- For a commit message, cover whichever of Why / What from `~/.gitmessage` is missing
- If no additions are needed (it is already complete), omit this whole section

## 指摘

- "<problem spot>" → <what is unnatural and how, in a few words>
- (List several points if there are several. If none, one line: 特に問題ありません)
```

## Notes

- For a multi-line body, you may separate points for the title line and the body.
- Do not change what the original means. Limit fixes to grammar and phrasing. No rewrites that change meaning.
- Match the corrected text and the points exactly.
  - List every change you made in the corrected text.
  - Do not change anything you did not list.
  - Do not silently reorder (What and Why, for example), rephrase or add sentences.
- Separate errors from preferences.
  - You may state a grammar or usage error as fact.
  - Do not present a rule that is not written in the prompt, skill or document as if it were a standard.
- If the intent is ambiguous and has several readings, do not pick one in the corrected text. State the readings and ask the user to confirm.
- Give missing content as an "追記案" after the corrected text, not as a point.
  - Base additions on facts confirmed from the conversation or diff. Mark anything unconfirmed as a guess.
