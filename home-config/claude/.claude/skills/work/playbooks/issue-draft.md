# Issue draft

Turn a problem or a report into a spec Issue that an agent can implement. You investigate and draft. The user reviews the spec on GitHub and labels it `reviewed`.

1. If a report or feature Issue #A is given, read it with `gh issue view`. Otherwise restate the problem with `in-your-own-words` and wait for the reply.
2. Read the code the problem touches.
3. Ask only about forks that change the result a lot, following `interview`. Skip its final summary. The label review is the confirmation.
4. Draft the spec from `~/.claude/skills/create-issue/templates/spec.md`.
   - Write test items for the high-risk parts.
   - List every point you guessed under "To confirm".
   - Keep one spec to one branch's worth of work. If the problem needs more, make several specs and fill "Depends on".
5. Create the spec Issue with `create-issue` (kind: spec, parent: #A), labels `spec` and `needs-review`. A new spec needs no draft approval.
6. Tell the user to read the spec and replace `needs-review` with `reviewed` when it is right.

**Rework** ("fix #N"): read the spec and its comments, edit the body with `gh issue edit`, and keep `needs-review`. If it carries `reviewed`, replace that label with `needs-review`.

**Reply:** the spec URL, the risk level, and the "To confirm" points.
