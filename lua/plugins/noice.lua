-- noice (LazyVim default): hide basedpyright's constant LSP progress messages (bottom-right mini view)
return {
  "folke/noice.nvim",
  opts = function(_, opts)
    opts.routes = opts.routes or {}
    table.insert(opts.routes, {
      filter = {
        event = "lsp",
        kind = "progress",
        cond = function(message) return vim.tbl_get(message.opts, "progress", "client") == "basedpyright" end,
      },
      opts = { skip = true },
    })
  end,
}
