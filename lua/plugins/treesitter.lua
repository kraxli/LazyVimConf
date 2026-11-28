-- nvim-treesitter (LazyVim main-branch opts) with the old exceptions and parsers
return {
  "nvim-treesitter/nvim-treesitter",
  opts = {
    highlight = { disable = { "csv", "tsv" } },
    indent = { disable = { "yaml" } },
    ensure_installed = { "r", "rnoweb", "latex", "csv", "julia", "python", "bash", "yaml", "markdown", "markdown_inline", "html", "css", "vimdoc" },
  },
}
