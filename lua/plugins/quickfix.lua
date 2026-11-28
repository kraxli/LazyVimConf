-- quicker.nvim + nvim-bqf (old quicker.lua / bqf.lua)
return {
  {
    "stevearc/quicker.nvim",
    event = "VeryLazy",
    -- stylua: ignore
    keys = {
      { "<leader>xq", function() require("quicker").toggle { focus = true } end, desc = "Toggle quickfix" },
      { "<leader>xl", function() require("quicker").toggle { focus = true, loclist = true } end, desc = "Toggle loclist" },
    },
    opts = {
      keys = {
        { ">", function() require("quicker").expand { before = 2, after = 2, add_to_existing = true } end, desc = "Expand quickfix context" },
        { "<", function() require("quicker").collapse() end, desc = "Collapse quickfix context" },
      },
    },
  },
  {
    "kevinhwang91/nvim-bqf",
    ft = "qf",
    opts = {
      preview = { auto_preview = false },
      func_map = { split = "-", vsplit = "|" },
    },
  },
}
