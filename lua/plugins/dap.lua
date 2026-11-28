-- nvim-dap (LazyVim dap.core extra): old F-keys + R adapter (dapX.lua)
local kos = require "kraxli.os"
local dap = function() return require "dap" end

return {
  "mfussenegger/nvim-dap",
  -- stylua: ignore
  keys = {
    { "<F5>", function() dap().continue() end, desc = "Debugger: Start" },
    { "<F6>", function() dap().pause() end, desc = "Debugger: Pause" },
    { "<F7>", function() dap().terminate() end, desc = "Debugger: Stop" },
    { "<S-F5>", function() dap().terminate() end, desc = "Debugger: Stop" },
    { "<C-F5>", function() dap().restart_frame() end, desc = "Debugger: Restart" },
    { "<F8>", function() dap().toggle_breakpoint() end, desc = "Toggle Breakpoint" },
    {
      "<F9>",
      function()
        vim.ui.input({ prompt = "Condition: " }, function(condition)
          if condition then dap().set_breakpoint(condition) end
        end)
      end,
      desc = "Conditional Breakpoint",
    },
    { "<F10>", function() dap().step_over() end, desc = "Debugger: Step Over" },
    { "<F11>", function() dap().step_into() end, desc = "Debugger: Step Into" },
    { "<F12>", function() dap().step_out() end, desc = "Debugger: Step Out" },
  },
  opts = function()
    local d = require "dap"
    d.adapters.r = {
      type = "server",
      port = "18721",
      name = "R",
      executable = {
        command = kos.is_win and "R.exe" or "R",
        args = { "--slave", "-e", "vscDebugger::.vsc.listenForDAP()" },
      },
    }
    d.configurations.r = {
      {
        type = "r",
        name = "Debug R-File",
        request = "attach",
        debugMode = "file",
        stopOnEntry = false,
        enableVariablesPanel = true,
      },
    }
  end,
}
