-- bufferline: old AstroNvim buffer keys (move with br/bl, close with bR/bL)
return {
  "akinsho/bufferline.nvim",
  -- stylua: ignore
  keys = {
    { "<leader>br", function() require("bufferline").move(-vim.v.count1) end, desc = "Move buffer left" },
    { "<leader>bl", function() require("bufferline").move(vim.v.count1) end, desc = "Move buffer right" },
    { "<leader>bR", "<Cmd>BufferLineCloseRight<CR>", desc = "Close buffers to the right" },
    { "<leader>bL", "<Cmd>BufferLineCloseLeft<CR>", desc = "Close buffers to the left" },
    { "<C-PageDown>", function() require("bufferline").cycle(vim.v.count1) end, desc = "Next buffer" },
    { "<C-PageUp>", function() require("bufferline").cycle(-vim.v.count1) end, desc = "Previous buffer" },
  },
}
