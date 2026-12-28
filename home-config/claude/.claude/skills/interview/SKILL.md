---
name: interview
description: Shared method for interviewing the user, one question at a time, until the caller's target is fully decided. Called by grill, grill-tdd, create-issue, pr-review and issue-draft. Rarely called directly.
disable-model-invocation: true
---

# Interview

Interview the user relentlessly about every aspect of the target until you reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one by one.

The caller gives you two things: the **target** (what must be decided) and the **stop condition** (where to end). Decide nothing beyond the target.

1. Ask one question at a time.
2. If the codebase can answer a question, read the code instead of asking. If a safe run can answer it, run it (a read-only command, a dry run, a throwaway script in a temp directory). Ask only about intent and preferences. Run nothing that has side effects.
3. Sort the target into two kinds of parts and keep the list:
   - **High risk:** calculation logic, permission checks, data conversion, state transitions. Mistakes are hard to notice.
   - **Low risk:** appearance, boilerplate, config files, throwaway scripts.
4. If the change touches file or directory structure, confirm that structure too.
5. When no branch is open, summarize the decisions as bullets, with the high/low risk list, and get the user's confirmation. Then return to the caller.
