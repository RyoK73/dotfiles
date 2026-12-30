---
title: "Home directory and user name notation"
---

- Write the home directory as `~` or `$HOME` in code and documents, not as `/home/<user>` or `/Users/<user>`. (Reason: the path breaks for another user or on Mac, and it exposes the user name.)
- Use the API of the language where `~` and `$HOME` are not expanded, such as `os.getenv("HOME")` in Lua.
- Write `<user>` where a document needs the user name itself.
- Leave files that a tool generates as they are.
