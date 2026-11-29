-- nvim-treesitter (LazyVim main-branch opts) with the old exceptions and parsers
return {
  "nvim-treesitter/nvim-treesitter",
  opts = {
    highlight = { disable = { "csv", "tsv" } },
    indent = { disable = { "yaml" } },
    ensure_installed = { "csv", "julia", "css" }, -- the rest comes from LazyVim core and the lang extras
  },
}
