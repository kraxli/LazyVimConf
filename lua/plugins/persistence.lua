-- sessions on <leader>S (AstroNvim layout); <leader>q is the quarto prefix
return {
  "folke/persistence.nvim",
  -- stylua: ignore
  keys = {
    { "<leader>qs", false },
    { "<leader>qS", false },
    { "<leader>ql", false },
    { "<leader>qd", false },
    { "<leader>Ss", function() require("persistence").load() end, desc = "Restore Session (cwd)" },
    { "<leader>SS", function() require("persistence").select() end, desc = "Select Session" },
    { "<leader>Sl", function() require("persistence").load({ last = true }) end, desc = "Restore Last Session" },
    { "<leader>Sd", function() require("persistence").stop() end, desc = "Don't Save Current Session" },
  },
}
