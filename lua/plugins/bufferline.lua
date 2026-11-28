-- bufferline: old AstroNvim buffer keys (move with br/bl, close with bR/bL)
local astro = function() return require("kraxli.astro").buffer end
return {
  "akinsho/bufferline.nvim",
  -- stylua: ignore
  keys = {
    { "<leader>br", function() astro().move(-vim.v.count1) end, desc = "Move buffer left" },
    { "<leader>bl", function() astro().move(vim.v.count1) end, desc = "Move buffer right" },
    { "<leader>bR", function() astro().close_right() end, desc = "Close buffers to the right" },
    { "<leader>bL", function() astro().close_left() end, desc = "Close buffers to the left" },
    { "<C-PageDown>", function() astro().nav(vim.v.count1) end, desc = "Next buffer" },
    { "<C-PageUp>", function() astro().nav(-vim.v.count1) end, desc = "Previous buffer" },
  },
}
