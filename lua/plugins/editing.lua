-- small editing plugins (old easy-align.lua, rainbow-delimiters.lua, vim-matchup.lua)
return {
  {
    "junegunn/vim-easy-align",
    -- stylua: ignore
    keys = { { "ga", "<Plug>(EasyAlign)", mode = { "n", "x" }, desc = "Easy Align" } },
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    submodules = false,
    event = "LazyFile",
    main = "rainbow-delimiters.setup",
    opts = {
      -- not in markdown notes: the markdown query is empty (only fenced code blocks would be coloured),
      -- but attaching parses every injected block and compiles a query per injected language on open.
      -- quarto (code-centric) keeps it.
      condition = function(bufnr)
        local ft = vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].filetype
        return ft and vim.bo[bufnr].buflisted and ft ~= "bigfile" and ft ~= "markdown"
      end,
    },
    -- stylua: ignore
    keys = {
      {
        "<leader>u(",
        function()
          local bufnr = vim.api.nvim_get_current_buf()
          require("rainbow-delimiters").toggle(bufnr)
          vim.notify(("Buffer rainbow delimiters %s"):format(require("rainbow-delimiters").is_enabled(bufnr) and "on" or "off"))
        end,
        desc = "Toggle rainbow delimiters (buffer)",
      },
    },
  },
  {
    "andymass/vim-matchup",
    event = "LazyFile",
    init = function()
      vim.g.matchup_matchparen_nomode = "i"
      vim.g.matchup_matchparen_deferred = 1
      vim.g.matchup_matchparen_offscreen = {}
    end,
  },
}
