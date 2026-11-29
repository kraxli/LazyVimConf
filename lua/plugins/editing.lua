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
      condition = function(bufnr)
        return vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].buflisted and vim.bo[bufnr].filetype ~= "bigfile"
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
