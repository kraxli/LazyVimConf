-- AstroNvim's icon set (lua/kraxli/icons.lua) for LazyVim's own icons: diagnostic signs + lualine
-- diagnostics, lualine git diff, dap signs. Other users: blink.lua (menu kinds), neo-tree.lua, trouble.lua,
-- options.lua (fold chars).
return {
  {
    "LazyVim/LazyVim",
    opts = function(_, opts)
      local i = require "kraxli.icons"
      local function sp(name) return i[name] .. " " end -- LazyVim's icons carry a trailing space
      return vim.tbl_deep_extend("force", opts, {
        icons = {
          diagnostics = {
            Error = sp "DiagnosticError",
            Warn = sp "DiagnosticWarn",
            Hint = sp "DiagnosticHint",
            Info = sp "DiagnosticInfo",
          },
          git = { added = sp "GitAdd", modified = sp "GitChange", removed = sp "GitDelete" },
          dap = {
            Stopped = { sp "DapStopped", "DiagnosticWarn", "DapStoppedLine" },
            Breakpoint = sp "DapBreakpoint",
            BreakpointCondition = sp "DapBreakpointCondition",
            BreakpointRejected = { sp "DapBreakpointRejected", "DiagnosticError" },
            LogPoint = sp "DapLogPoint",
          },
        },
      })
    end,
  },
}
