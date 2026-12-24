-- conform.nvim (old conform.lua); format-on-save stays off (vim.g.autoformat = false)

--- :Format [range] (old AstroNvim command; the key is LazyVim's <leader>cf)
local function create_format_command()
  vim.api.nvim_create_user_command("Format", function(args)
    local range = nil
    if args.count ~= -1 then
      local end_line = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
      range = { start = { args.line1, 0 }, ["end"] = { args.line2, end_line:len() } }
    end
    require("conform").format { async = true, range = range }
  end, { desc = "Format buffer", range = true })
end

return {
  {
    "stevearc/conform.nvim",
    keys = {
      { "<leader>cI", function() vim.cmd.ConformInfo() end, desc = "Conform information" },
    },
    opts = {
      default_format_opts = { lsp_format = "fallback" },
      formatters_by_ft = {
        ["*"] = { "injected" },
        toml = { "taplo" },
        sql = { "sqlfluff" },
        python = { "ruff_organize_imports", "ruff_format" }, -- ruff only (was isort + black)
      },
      formatters = {
        prettier = { options = { ft_parsers = { markdown = "markdown" } } },
      },
    },
  },
  {
    -- :Format is created when conform loads (`cmd` loads it on first use). Not in `init`: a spec's `init`
    -- replaces LazyVim's, which registers conform with LazyVim.format (<leader>cf, <leader>uf/uF, autoformat).
    "stevearc/conform.nvim",
    cmd = { "Format" },
    opts = function() create_format_command() end,
  },
}
