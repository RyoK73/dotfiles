# Bug fix

Fix what is broken, on evidence. Every changed line traces to runtime evidence.

A change that "might help" is a hypothesis, not a fix, so it does not ship. When evidence refutes a hypothesis, revert what it motivated. Ship the smallest change the evidence justifies.

1. **Reproduce it yourself.** Run the command or test that shows the symptom.
   - If it won't reproduce, tighten the conditions or add logging until it fires.
   - Ask the user to reproduce only when you can state a specific reason you can't reach it.
2. **Narrow the cause.** List candidate hypotheses and rule them out with runtime evidence until one survives.
   - When program state is unclear, add logging and read the real values.
   - For regression history, use `why`.
3. **Write the failing test first.** Follow `tdd`. If a test would be expensive or brittle, say so and use a real reproduction command instead.
4. **Make the smallest fix.** Change only what the evidence justifies. Cleanups go in a separate commit.
5. **Clean the comments.** Follow `no-comments`.
6. **Verify the same way you reproduced.** The original repro now passes and the existing tests pass. Follow `prove-it-works`.
7. Keep the failing test and the fix as separate commits (commit only when the user asks).

**Reply:** what was broken, root cause, fix, how you verified. Paste the failing and the passing output verbatim.
