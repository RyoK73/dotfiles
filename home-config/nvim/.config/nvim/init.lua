-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

-- 全体のデフォルト
vim.g.scrollbar_v2_notice = false
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2

-- シェル系だけTabでインデントに
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "sh", "zsh" },
  callback = function()
    vim.opt_local.expandtab = false
  end,
})

--- 折りたたみ設定
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 0 --- #は展開され、##以降は格納される
vim.o.foldmethod = "expr"
vim.o.foldtext = "" -- 任意; 既定の折り畳み表示が嫌いな人用

local groups = {
  "Normal",
  "NormalNC",
  "NormalFloat",
  "LineNr",
  "CursorLineNr",
  "SignColumn",
  "EndOfBuffer",
  "FoldColumn",
  "Folded",
  "StatusLine",
  "StatusLineNC",
  -- カーソル行・カラム
  "CursorLine",
  "CursorColumn",
  -- "ColorColumn",
  -- ウィンバー / タブライン(bufferline.nvim使用中とのことなので特に重要)
  "WinBar",
  "WinBarNC",
  -- "TabLine",
  "TabLineFill",
  -- "TabLineSel",
  -- markdown系(見出しの背景バーやコードブロック背景)
  "@markup.heading.1.markdown",
  "@markup.heading.2.markdown",
  "@markup.heading.3.markdown",
  "@markup.heading.4.markdown",
  "@markup.heading.5.markdown",
  "@markup.heading.6.markdown",
  -- "@markup.raw.block.markdown", -- コードブロック背景
  "RenderMarkdownH1Bg", -- render-markdown.nvim を使っている場合
  "RenderMarkdownH2Bg",
  "RenderMarkdownH3Bg",
  "RenderMarkdownCode",
  "RenderMarkdownCodeInline",
}

for _, group in ipairs(groups) do
  vim.api.nvim_set_hl(0, group, { bg = "none" })
end
