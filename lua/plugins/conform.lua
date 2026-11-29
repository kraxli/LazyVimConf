-- conform.nvim (old conform.lua); format-on-save stays off (vim.g.autoformat = false)
return {
  "stevearc/conform.nvim",
  -- stylua: ignore
  keys = {
    { "<leader>lf", function() vim.cmd.Format() end, desc = "Format buffer" },
    { "<leader>lI", function() vim.cmd.ConformInfo() end, desc = "Conform information" },
  },
  init = function()
    vim.api.nvim_create_user_command("Format", function(args)
      local range = nil
      if args.count ~= -1 then
        local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
        range = { start = { args.line1, 0 }, ["end"] = { args.line2, end_line:len() } }
      end
      require("conform").format { async = true, range = range }
    end, { desc = "Format buffer", range = true })
  end,
  opts = {
    default_format_opts = { lsp_format = "fallback" },
    formatters_by_ft = {
      ["*"] = { "injected" },
      toml = { "taplo" },
      lua = { "stylua" },
      sh = { "shfmt" },
      sql = { "sqlfluff" },
      python = { "ruff_organize_imports", "ruff_format" }, -- ruff only (was isort + black)
    },
    formatters = {
      prettier = { options = { ft_parsers = { markdown = "markdown" } } },
    },
  },
}
