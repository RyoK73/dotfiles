---
title: "Writing rule files"
paths:
  - "**/.claude/rules/**"
  - "**/dotfiles/**/rules/**"
---

## Where a rule goes

- Put a rule for one language in `rules/languages/<language>.md`, with `paths`.
- Put a rule for one tool or framework in `rules/tools/<tool>.md`, with `paths`.
- Put a rule that applies to every language in `rules/common/<topic>.md`. Omit `paths`, or use `paths` only for a file type such as `**/*.md`.
- Start a new file from `.claude/templates/rule-language.md` or `.claude/templates/rule-tool.md`.
- Save files in the dotfiles repository, not in `~/.claude/rules/`. That directory holds symlinks created by stow.

## How to write a rule file

- Write in English.
- Start the file with YAML frontmatter. Set `title`. Set `paths` as a YAML list with each glob in double quotes.
- Keep one topic in one file. Name the file after the topic.
- Write one rule per line. Add the reason in parentheses only when the rule is unclear without it.
- Write a rule as an instruction. Put the action first.
- Do not repeat a rule that another file holds. Point to that file instead.
- Do not write a rule that a linter, formatter, or type check can enforce.

## Before you add a rule

- Read the files in `rules/common/` and the file for the same language or tool. Check for a duplicate or a conflict.
- If an existing rule says the opposite, ask the user which one wins.
