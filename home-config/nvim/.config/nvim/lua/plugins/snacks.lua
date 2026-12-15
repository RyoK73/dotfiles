return {
  "folke/snacks.nvim",
  opts = {
    explorer = { enabled = true },
    notifier = { enabled = false },
    picker = {
      win = {
        input = {
          keys = {
            ["<Tab>"] = { "list_down", mode = { "i", "n" } },
            ["<S-Tab>"] = { "list_up", mode = { "i", "n" } },
          },
        },
        list = {
          keys = {
            ["<Tab>"] = { "list_down", mode = { "n", "x" } },
            ["<S-Tab>"] = { "list_up", mode = { "n", "x" } },
          },
        },
      },
      sources = {
        explorer = {
          hidden = true, -- 隠しファイルを表示
        },
        files = {
          hidden = true, -- 隠しファイルを表示
        },
      },
    },
    indent = {
      enabled = true,
      scope = {
        enabled = false,
      },
    },
  },
}
