---
title: "Constraints when working on LazyVim and Neovim"
---

- `:LspInfo` is deprecated. Do not suggest it.
- Use these instead to check LSP state:
  - `:checkhealth vim.lsp`
  - `:lua =vim.lsp.get_clients()` (lists the attached clients)
  - `:LspLog` (you can also `Read` the log file directly)
