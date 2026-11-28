-- vim-dadbod-ui (LazyVim lang.sql): <leader>D is the codediff prefix (old config) -> DBUI on <leader>Du
return {
  "kristijanhusak/vim-dadbod-ui",
  optional = true,
  -- stylua: ignore
  keys = {
    { "<leader>D", false },
    { "<leader>Du", "<cmd>DBUIToggle<CR>", desc = "Toggle DBUI" },
  },
}
