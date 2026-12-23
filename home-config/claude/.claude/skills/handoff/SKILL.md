---
name: handoff
description: Use to pass an idea, a finding, a decision or planned changes from this conversation to another running Claude Code session. Not for starting a new worktree session (use herdr-start) or delegating to a subagent.
argument-hint: "[target session name] [note]"
disable-model-invocation: true
---

# handoff

Send what this conversation produced to another session. The receiver sees only the message, so it must make sense without this conversation.

1. Run `ListAgents`. Take the target from `$ARGUMENTS`. If it names none, or matches several, ask with `AskUserQuestion`. Address a session by name, adding ` [ref]` only when two share the name.
2. Draft the message in the language of the conversation, using the items below. Omit an item that does not apply, heading and all.
3. Show the target and the full message. Send with `SendMessage` after the user approves.

| Item                                             | When             |
| ------------------------------------------------ | ---------------- |
| One-line summary, as the first line              | Always           |
| Which topic of the receiver's work this is about | Always           |
| Content, marked as confirmed, inferred or idea   | Always           |
| Request: implement, consider, reply, or FYI only | Always           |
| Reason and background                            | If any           |
| Decisions and open points                        | If any           |
| Target files, and what this session will not touch | If files change |

**Reply:** the target and the send result. A successful send does not mean the receiver read it: it may hold the message for its user's approval.
