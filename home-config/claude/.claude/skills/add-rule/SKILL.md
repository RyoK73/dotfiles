---
name: add-rule
description: Use to add a per-language, per-framework or per-tool preference (for example "in TypeScript use Temporal, not Date") to the global ~/.claude/rules/ as a rules file with `paths`. Decides the target file and paths, and detects duplicate or conflicting rules. Use for "ルールを追加して", "〇〇では常に△△を使うようにして" and "この言語のこだわりを記録して". Not for project-level .claude/rules/.
argument-hint: [rule to add]
allowed-tools: [Read, Edit, Write, Glob, Bash]
---

# add-rule

Append a per-language, per-framework or per-tool preference to a global rules file. Manage it with `paths`, so it loads only when you handle matching files.

## Argument

```
$ARGUMENTS
```

- With an argument: treat it as the rule to add.
- Without: ask what rule to add.

## Premises

- Save to the dotfiles side, `~/dev/dotfiles/home-config/claude/.claude/rules/`.
  - `~/.claude/rules/` is managed as symlinks to dotfiles. Do not create files there directly, because they would fall outside dotfiles.
- Only global rules. Do not touch a project's `.claude/rules/`.
- Do not create an index file.
- Put language and tool files flat in `rules/`, with no subdirectories.
  - Rules in subdirectories (under `develop/`) are loaded too. This was confirmed in a real session.
  - Use `develop/` only for policies that do not depend on a language or tool.

## Steps

### Step 1: Read the input

Identify the rule content and the target language, framework or tool. If the target has several readings or cannot be identified, ask the user. Do not assume.

### Step 2: Decide kind, file name and paths

| Kind | File name | Example |
|---|---|---|
| Language | `lang-{language}.md` | `lang-typescript.md` |
| Framework or tool | `tool-{name}.md` | `tool-react.md`, `tool-docker.md` |
| Policy independent of language or tool | append to an existing file under `develop/` | `develop/naming.md` |

Decide `paths` from this table.

| Target | paths |
|---|---|
| typescript | `**/*.ts`, `**/*.tsx` |
| javascript | `**/*.js`, `**/*.jsx`, `**/*.mjs` |
| python | `**/*.py` |
| lua | `**/*.lua` |
| go | `**/*.go` |
| rust | `**/*.rs` |
| shell | `**/*.sh`, `**/*.zsh` |
| react | `**/*.tsx`, `**/*.jsx` |
| docker | `**/Dockerfile*`, `**/compose*.y*ml` |

- For a target not in the table, ask the user for the extensions or file names.
- Add the new mapping to this table in this SKILL.md for next time.
- Write `paths` as a YAML list, with each glob in double quotes.
- The base directory of `paths` is the session's primary working directory.

### Step 3: Check existing rules

- `Glob` `rules/**/*.md`.
- If a file for the same target exists, `Read` it.
- To check duplicates and conflicts, also `Read` the rules without `paths` (under `develop/`, `documentation.md`, and so on).

### Step 4: Detect duplicates and conflicts

- If the same rule already exists, it is a **duplicate**. Do not add it. Report that.
- If an existing rule says the opposite, it is a **conflict**. Ask the user which wins.
  - If replacing, name the line to replace.

### Step 5: Propose and get approval

Before writing, show and get approval for:

- the target file (new or append)
- `paths`
- the section to append to
- the content to append

### Step 6: Write

- **New file:** `Write` from the template below.
- **Append:** `Edit` to add one line to the matching section.

#### Template for a language file

Fix only the headings. Omit a section that has no content.

````markdown
---
paths:
  - "{glob}"
---

# {Language}

## Standard library and API choices

## Types and data structures

## Naming

## Prohibitions
````

Write one item per line. Add the reason when needed. Example:

```markdown
- Use `Temporal`, not `Date`, for dates and times. (Reason: time zones become explicit.)
```

Tool files use the same template.

### Step 7: Check it is applied

- Check that `~/.claude/rules/` has a link to the file.

```bash
ls -l ~/.claude/rules/
```

- If there is no link, show this stow command. Run it only after the user approves.

```bash
stow -d ~/dev/dotfiles/home-config claude
```

### Step 8: Report

```
追加しました: {saved path}
種別: {言語 | ツール | 全体} | paths: {globs}
内容: {the rule added}
反映: {リンク済み | stowが必要}
```

## Notes

- A rules file loads when you Read, Write or Edit a matching file. In a session with no matching file yet, it may not load.
- Frontmatter that does not parse as YAML is ignored, and the file loads as a rule without `paths` for everything. Keep the format exact.
- To check what loaded, use `claude --debug` or the log of the `InstructionsLoaded` hook.
