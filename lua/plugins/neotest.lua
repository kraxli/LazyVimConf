-- neotest (LazyVim test.core extra): old AstroNvim layout on <leader>T; <leader>t = terminals
local nt = function() return require "neotest" end
return {
  {
    "nvim-neotest/neotest",
    optional = true,
    -- stylua: ignore
    keys = function()
      return {
        { "<leader>T", "", desc = "+tests" },
        { "<leader>Tt", function() nt().run.run() end, desc = "Run test" },
        { "<leader>Td", function() nt().run.run({ strategy = "dap" }) end, desc = "Debug test" },
        { "<leader>Tf", function() nt().run.run(vim.fn.expand "%") end, desc = "Run all tests in file" },
        { "<leader>Tp", function() nt().run.run(vim.fn.getcwd()) end, desc = "Run all tests in project" },
        { "<leader>T<CR>", function() nt().summary.toggle() end, desc = "Test Summary" },
        { "<leader>To", function() nt().output.open() end, desc = "Output hover" },
        { "<leader>TO", function() nt().output_panel.toggle() end, desc = "Output window" },
      }
    end,
    opts = function()
      -- one-line virtual text for neotest diagnostics (old neotest.lua)
      vim.diagnostic.config({
        virtual_text = {
          format = function(diagnostic)
            return diagnostic.message:gsub("\n", " "):gsub("\t", " "):gsub("%s+", " "):gsub("^%s+", "")
          end,
        },
      }, vim.api.nvim_create_namespace "neotest")
    end,
  },
  {
    "mfussenegger/nvim-dap",
    optional = true,
    keys = { { "<leader>td", false } }, -- test.core's debug-nearest; now <leader>Td
  },
}
