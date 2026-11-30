-- noice (LazyVim default): hide basedpyright's constant LSP progress messages (bottom-right mini view).
-- Command line: vim.g.kraxli_cmdline (lua/config/options.lua) = "classic" (bottom line, like AstroNvim) or
-- "popup" (LazyVim's centred popup).
return {
  "folke/noice.nvim",
  opts = function(_, opts)
    if vim.g.kraxli_cmdline ~= "popup" then
      opts.cmdline = opts.cmdline or {}
      opts.cmdline.view = "cmdline"
      -- show the typed `:` `/` `?` `:!` `:lua` … instead of noice's icons (syntax highlighting stays)
      opts.cmdline.format = opts.cmdline.format or {}
      for _, f in ipairs { "cmdline", "search_down", "search_up", "filter", "lua", "help", "calculator" } do
        opts.cmdline.format[f] = vim.tbl_extend("force", opts.cmdline.format[f] or {}, { conceal = false, icon = "" })
      end
    end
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
