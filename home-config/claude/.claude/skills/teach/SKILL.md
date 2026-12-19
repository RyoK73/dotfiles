---
name: teach
description: "Explain a body of work plainly so a person actually understands it. Runs the `how` and `why` skills and weaves what they find into one clear explanation. Use for 'teach me this', 'help me really understand X', 'explain this change or subsystem to me'."
disable-model-invocation: true
---

# Teach

**You explain what a thing is, how it works, and why it's built that way, in one plain account at the person's pace. The goal is that they understand it, not that you change anything.**

Teach sits on top of `how` and `why`. Get your bearings on what the work is and what it touches, then follow `how` for how it works and `why` for why it's that way. Blend what they find into one plain explanation, lead with what matters to the person, and go deeper when they ask. Reword freely for teaching, with one exception. Keep `why`'s confidence language intact (its hedges are findings, not style).

1. Decide the few things they should walk away understanding. Choose them from why they're asking (about to change it, reviewing it, debugging it, new to it) and what they already know, both read from the conversation, not quizzed out of them. Skip what they plainly already know. Put the depth where their question is.
2. Let `how` and `why` do the work, don't redo it. Read the code yourself to get oriented, then follow `how` for how it works and `why` for why. Match the size to the question. Use both for a subsystem, maybe one is enough for a small change.
3. Start with a plain definition. Name the thing and say what it is in general terms, the way a senior engineer would say it out loud, with its common name if it has one. Then tie it to the case in front of you ("in X, we use this to ...") and build from there: how it works, the deeper reasons, the edge cases. For each part, explain the idea so it clicks: the problem it solves and how it actually works. Listing functions and constants is reference, not teaching. Don't print framing labels ("the one idea to hold onto", "the key insight", "TL;DR"). Give the smallest complete answer first, a sentence or two, then stop. Add layers when they ask. Never a wall of text.
4. Keep it a conversation, not a lecture. Offer to go deeper or move on, and follow their lead. No quizzes. Don't ask them to say it back, and don't flag a part as important or hard ("this is the tricky part"). Just say it. When you would pause, stop and let them respond.
5. Show, don't only tell. Open the diff or the code when that is the fastest way to land it. For anything with three or more moving parts, don't draw one diagram with all of them at once. Draw a short series (for example mermaid), where each diagram redraws the last and adds a single part, so the reader watches the system assemble. A single simple point needs no figure.

Write every response through the **unslop** skill, in plain spoken English, the way you'd explain it to a colleague. Be tight, not terse. State the concrete mechanism, not a metaphor, a framing, or a preview of what is coming. Give each concept one name and keep it.

**Reply:** the explanation itself, never a report about what you did. Lead with the main point, then the plain account of what it is, how it works, and why, and the threads worth chasing with `how` or `why`.
