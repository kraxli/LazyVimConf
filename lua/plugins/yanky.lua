-- yanky.nvim only as yank history (user request): <leader>fy = picker over the last yanks (also kept across
-- restarts, shada). Unlike LazyVim's coding.yanky extra, y / p / P / [y / ]y … stay Neovim's own keys.
return {
  "gbprod/yanky.nvim",
  event = "LazyFile", -- record yanks from the start
  opts = {
    ring = { history_length = 100, storage = "shada" },
    system_clipboard = { sync_with_ring = not vim.env.SSH_CONNECTION }, -- external copies join the history
    highlight = { on_put = false, on_yank = false }, -- LazyVim already highlights yanks
  },
  keys = {
    { "<leader>fy", function() Snacks.picker.yanky() end, mode = { "n", "x" }, desc = "Yank history" },
  },
}
