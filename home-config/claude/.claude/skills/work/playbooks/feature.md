# Feature

Add new behavior in small, verifiable steps.

1. **Restate the goal.** One to three sentences on what the user wants to be able to do. If the reading is wrong, the user fixes it here.
2. **Read the affected code.** Read the files you will touch and their callers. If a similar implementation exists, match it.
3. **Name the data shape first.** If the change crosses a function boundary, write down the types, structs, or tables before any logic.
4. **Split into small units.** Each unit is small enough to verify on its own. Put them in order on the todo list.
5. **For each unit: build, verify, move on.** Verify per `prove-it-works`. Add tests for the new behavior, written per `tdd` (test behavior, not implementation).
6. **If several designs are valid**, put the options and tradeoffs in a table and let the user choose.
7. **Clean the comments.** Follow `no-comments`.

**Reply:** what you built, what you chose and why, how you verified it with the output, open decisions. Use a table for design alternatives.
