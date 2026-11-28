-- grug-far: search/replace (old grug-far.lua), keys fitted into LazyVim's <leader>s group
local grug = function() return require "kraxli.grug" end
local is_valid = function() return require("kraxli.astro").buffer.is_valid() end

return {
  "MagicDuck/grug-far.nvim",
  opts = { windowCreationCommand = "split", transient = true },
  -- stylua: ignore
  keys = {
    { "<leader>sr", function() grug().open() end, desc = "Search/Replace workspace" },
    { "<leader>sr", function() grug().open(nil, "search") end, mode = "x", desc = "Search/Replace selection" },
    { "<leader>sS", function() grug().open(nil, "paths") end, mode = "x", desc = "Search/Replace within selection" },
    {
      "<leader>se",
      function()
        local ext = is_valid() and vim.fn.expand "%:e" or ""
        grug().open { prefills = { filesFilter = ext ~= "" and "*." .. ext or nil } }
      end,
      desc = "Search/Replace filetype",
    },
    {
      "<leader>sf",
      function() grug().open { prefills = { paths = is_valid() and vim.fn.expand "%" or nil } } end,
      desc = "Search/Replace file",
    },
    {
      "<leader>sx",
      function()
        local word = vim.fn.expand "<cword>"
        if word ~= "" then
          grug().open { startCursorRow = 4, prefills = { search = word } }
        else
          vim.notify("No word under cursor", vim.log.levels.WARN, { title = "Grug-far" })
        end
      end,
      desc = "Replace current word",
    },
    { "]S", function() grug().jump(1) end, desc = "Next grug-far match" },
    { "[S", function() grug().jump(-1) end, desc = "Previous grug-far match" },
  },
}
