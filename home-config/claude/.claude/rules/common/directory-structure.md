---
title: "Directory structure (vertical codebase)"
---

- Split directories by what the code does (domain or feature), not by technical kind such as `components/`, `hooks/`, or `utils/`. (Reason: one change stays in one place.)
- Put all code of one feature in its directory, including UI, logic, types, and tests. Place a file by asking whether it changes when the feature changes.
- Keep a framework's routing directory thin. Implement in the feature directory and only wire it up from the route.
- Move code that several features use into its own feature directory. Do not create a catch-all `common/` or `shared/` directory.
- Keep generic UI parts and generic functions that belong to no domain in their own directories.
- Declare the public interface of a feature in one entry file. Do not import other files of that feature from outside.
- Split a large feature directory into subdirectories by responsibility, not by technical kind. Publish them only through the feature's entry file.
