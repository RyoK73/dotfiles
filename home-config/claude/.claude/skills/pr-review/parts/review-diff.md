# Review diff

Review the changes on the current branch against `origin/main` and return a list of findings. This part only reads. It does not edit files, ask the user, create Issues or open PRs. The caller supplies the **intent** of the change (from an interview with the user, or from a spec Issue).

## 1. Pre-check

```bash
git status
git fetch origin main
git log origin/main..HEAD --oneline
```

- Not a Git repository: say so and stop.
- No commits ahead of `origin/main`: say "no commits found, commit first" and stop.
- Use `origin/main..HEAD` for every `git log` and `git diff`. A stale local `main` mixes already-merged commits into the diff.
- If `git fetch` fails, say so, and state that you are using a stale `origin/main`. Continue.

## 2. Gather

```bash
git branch --show-current
git log origin/main..HEAD --oneline
git diff origin/main..HEAD --stat
git diff origin/main..HEAD
```

Do not judge from the diff alone. Before reviewing, also check the following, so each finding has evidence.

- **Static checks:** run the project's type check, lint and build. Read the results.
- **Callers:** search where each added or changed function, type and module is used (or not used).
- **Definitions:** read what the change depends on: DB schema, migrations, config files, environment variables.
- **Existing tests:** find which tests cover the changed code and what they verify.

## 3. Understanding

Write your own reading of the change:

- **What changed:** list of files, functions and settings.
- **Size:** small fix / feature / refactor / breaking change.
- **Structure and flow:** extracted functions, changed dependencies.

## 4. Evidence rules

- Write a finding only after you checked evidence in code, config or a run result.
- Evidence you checked is "confirmed". State how (the file you read, the command you ran).
- Evidence you did not check is "guess". A guess is severity Low or below, or you check it before reporting.
- Never state a guess as fact. Write "may be", not "is".
- A finding with no caller and no confirmed harm is never High.
- Do not invent findings to fill an axis. If an axis has nothing, write "no findings".
- If the user doubts a finding's evidence, check again. If it was wrong, withdraw it quickly and update the count.

## 5. Six axes

**Axis 1: Security**
- Is input validated and sanitized (SQL injection, XSS, command injection and similar)?
- Are authentication and authorization checks missing?
- Are secrets, API keys or passwords exposed in code or logs?
- Is external input used as is?
- Do dependencies have known vulnerabilities?

**Axis 2: Readability and maintainability**
- Do variable, function and class names convey intent?
- Are responsibilities clearly separated (single responsibility)?
- Is logic duplicated?
- Is there tight coupling or a hidden dependency that makes future changes hard?
- Does complex logic have the minimum comment, and does it say WHY?

**Axis 3: Performance**
- Are there DB or API calls inside loops (N+1)?
- Is there needless recomputation or re-rendering?
- Are there memory leaks or missed resource releases?
- Is large-data handling considered (pagination, streaming)?
- Is the cache used well, or invalidated correctly?

**Axis 4: Impact**
- Does the change break existing features or other modules?
- Are type and interface changes consistent?
- Are config, environment variable or migration changes missing?
- Is too much packed into one PR (mixed responsibilities)?
- If an external API or DB schema changes, is backward compatibility kept?

**Axis 5: Error handling**
- Are exceptions and errors caught and handled?
- Are resources (files, DB connections, locks) released on error?
- Do error messages carry enough information to find the cause?
- Are timeouts and retries for external APIs and the DB considered?
- Do user-facing errors avoid leaking internal information?

**Axis 6: Tests**
- Do high-risk changes (calculation logic, permission checks, data conversion, state transitions) have tests?
- Do tests cover boundaries and failure cases as well as the normal case?
- Are test names written as the expected behavior (what should happen in what situation)?
- Do tests avoid depending on internals, so they pass when the implementation changes but the behavior stays?
- Does the change break existing tests?

Base test findings on the existing tests found in step 2 and on test run results. If you did not run the tests, say so and treat the finding as a guess. Do not report missing tests for low-risk parts (appearance, boilerplate, config files).

## 6. Severity

Give each finding one severity.

| Severity | Criterion |
|---|---|
| 🔴 High | Meets a "fatal" criterion below (the app breaks, data is lost, an irreversible side effect) |
| 🟡 Medium | Works now but becomes technical debt later (design, maintainability, missing tests) |
| 🟢 Low | No harm if left, but fixing improves quality (style, minor improvements) |

## 7. Class

Separately from severity, give each finding one class. The class decides whether to fix it on this branch or move it to an Issue.

| Class | Criterion | Default handling |
|---|---|---|
| Fatal | Meets one of criteria 1 to 4 below, and you confirmed from code or a run that it really happens | Fix on the branch |
| Needs judgment | Performance, UX and similar, where the degree decides whether it is fatal | Show a recommendation. The user decides |
| Non-fatal | The app does not break, but improving it is better | Decide branch or Issue by the rule in step 8 |

Fatal criteria:

1. The app does not start, a main operation cannot finish, or it crashes.
2. User data is lost, corrupted or visible to others.
3. A security incident such as an auth bypass or a leaked secret.
4. An irreversible side effect (for example a destructive production DB migration).

- A High finding is always class Fatal. Never give High to a finding outside criteria 1 to 4.
- Always attach decision material (measured values, scope of impact, how to reproduce) to a "Needs judgment" finding. Example: "freezes 2 seconds on this operation" leans fatal. "0.3 seconds more latency" leans non-fatal.
- Humans judge the degree. You propose the class and a recommendation. You do not decide for them.

## 8. Fix on the branch, or make an Issue

Decide by the nature of the fix (should the responsibility be separate), not by severity. The default is "fix on the branch".

Choose "Issue" only when one of these applies:

1. The problem is in code this branch did not change (existing debt, a bug in another feature).
2. The fix reaches another responsibility or feature, or needs a design change, and is large enough to deserve its own PR.
3. The fix needs prior measurement, investigation or a spec discussion, so this PR cannot settle it.

Fix these on the branch even if the severity is low:

- Readability, type, duplication or documentation gaps in code this branch added or changed.
- Fixes of a few to a few dozen lines, where creating an Issue, branch and PR costs more than the fix.

## Output

Return, in this order:

1. The pre-check result and the understanding (step 3).
2. The commands you ran for static checks and their result.
3. The findings. For each: file path, place (`path:line`), axis, severity, class, finding, evidence (confirmed with how, or guess), fix, recommendation ("fix on branch" or "Issue"), and which step 8 criterion applies.
4. Files you excluded (generated files, lock files) with the reason.
5. At least one good point of the change, with the file or place.
