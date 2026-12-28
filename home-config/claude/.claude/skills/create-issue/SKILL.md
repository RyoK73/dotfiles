---
name: create-issue
description: Create, or update, one GitHub Issue of kind report, feature or spec. Check open Issues of the same kind first. If it is a duplicate, do nothing. If there is new information, comment. If the body is stale, edit it. Otherwise draft title, body and labels from a template, get approval, then create. A new spec from the work playbook issue-draft needs no approval. Use for "make this an Issue".
argument-hint: [kind: report | feature | spec] [what the Issue is about]
---

# Create issue

Three kinds of Issue:

- `report`: why something matters, what was observed, where the bug may be. Template: `templates/report.md`. Label: `report`.
- `feature`: a request for a capability that does not exist yet. The design is not decided. Template: `templates/feature.md`. Label: `feature`.
- `spec`: the design document an agent implements. Template: `templates/spec.md`. Label: `spec`. A spec is a sub-issue of the report or feature it came from.

Pick `report` for a problem that was observed, and `feature` for a wanted capability. If the choice is unclear, confirm it with the user when you show the draft.

A new spec also gets the label `needs-review`. Never add `reviewed`. Only the user adds it.

Write Issue titles, bodies and comments in Japanese. Break the line after each `。`. Do not prefix titles with `feat:` or similar.

## Steps

1. Check `gh auth status` and that `origin` is on github.com. If a label you need does not exist in the repository (`gh label list`), propose running `~/dev/dotfiles/scripts/create-labels.sh`.
2. Read the topic from the arguments and the conversation. Read the code to confirm facts. Do not ask the user what the code can answer. Settle the remaining open points with `interview`.
3. Find existing open Issues of the same kind: `gh issue list --state open --label <kind> --json number,title,body`. Judge: **new**, **duplicate** (do nothing), **add** (comment with missing information), **update** (edit a stale body).
4. Draft from the template. Mark guesses as guesses. Write only confirmed facts as facts.
5. Show the judgment and the draft together, then act only after one approval. Exception: a **new** spec from `issue-draft` is created without approval.
   - New: show the title, labels and body, then create the Issue.
   - Add: show the comment, then post it.
   - Update: show the body before and after, then edit it.
6. For a spec with a parent report or feature #A: link it as a sub-issue of #A (`gh issue create --parent A`, needs gh 2.94.0 or later). If that is unavailable, put `Refs #A` in the body.
7. Write the body to a scratch file and pass it with `--body-file`. Report the action, the number and the URL.

If a command fails, report the error as is. Retry only after approval.

## Called from another skill

`pr-review` and the `work` playbooks call this skill once per finding. The caller already got the user's approval of the judgment (new, duplicate, add, update) and of the target Issue number, so use it. Do not ask for it again.

Do not skip step 5. The body, comment and labels are not yet approved. Show the draft for each finding and write only after approval.

The caller gives:

- kind (`report`, `feature` or `spec`), the judgment, and the target Issue number for add and update
- the branch name, written in the body as a ref (no PR, since none exists yet)
- the place (`path:line`), the finding, the evidence (confirmed or guess), and a suggested fix

Do not write severity or axis in the Issue.
