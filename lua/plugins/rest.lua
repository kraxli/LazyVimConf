-- kulala.nvim (LazyVim util.rest extra): shares the <leader>R prefix with refactoring.nvim (refactoring.lua owns
-- the "+refactor / rest" group label). Its keys are mostly local to .http buffers, where they take precedence.
return {
  "mistweaverco/kulala.nvim",
  optional = true,
  keys = { { "<leader>R", false } }, -- drop kulala's own "+Rest" group stub (one label only)
}
