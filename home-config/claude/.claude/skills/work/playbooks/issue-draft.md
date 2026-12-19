# Issue draft

Turn a problem or a report into a spec Issue that an agent can implement. The user decides the spec and the test items. You ask, investigate and record.

1. If a report or feature Issue #A is given, read it with `gh issue view`. Otherwise restate the problem with `in-your-own-words` and wait for the reply.
2. Follow `grill-tdd` steps 1 and 2: the interview and the test items. Put the interview's scope in one branch's worth of work. If the problem needs more, make several specs.
3. Create the spec Issue with `create-issue` (kind: spec, parent: #A). Leave `ready-for-ai` off.
4. Tell the user to read the spec and add `ready-for-ai` when it is right.

**Reply:** the spec URL, the risk level, and any open question left in the spec.
