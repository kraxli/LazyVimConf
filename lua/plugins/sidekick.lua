-- sidekick.nvim (LazyVim ai.sidekick extra + old sidekick.lua / sidekickX.lua)
local cli = function() return require "sidekick.cli" end
local toggle_installed = function() cli().toggle { filter = { installed = true } } end

local function agy_tool()
  return {
    cmd = { "agy" },
    is_proc = "\\<agy\\>",
    url = "https://github.com/google-gemini/antigravity",
    resume = { "--continue" },
    continue = { "--continue" },
    format = function(text)
      require("sidekick.text").transform(
        text,
        function(str) return str:gsub("([^%w/_%.%-])", "\\%1") end,
        "SidekickLocFile"
      )
    end,
  }
end

return {
  {
    "folke/sidekick.nvim",
    opts = {
      nes = {
        enabled = false,
        debounce = 200,
        diff = { inline = "words", show = "always" },
        signs = true,
        jumplist = true,
      },
      cli = {
        watch = true,
        -- dump: lines copied from tmux for scrollback (<Esc><Esc> / mouse wheel); default 2000 (user request)
        mux = { enabled = false, dump = 20000 },
        win = {
          keys = {
            stopinsert = false,
            hide_ctrl_q = { "<c-q>", "hide", mode = "nt", desc = "hide the terminal window" },
          },
        },
        tools = {
          claude = { cmd = { "claude" } },
          gemini = { cmd = { "gemini" } },
          antigravity = agy_tool(),
          agy = agy_tool(),
          copilot = { cmd = { "copilot", "--banner", "--allow-tool", "write" } },
        },
      },
    },
    -- stylua: ignore
    keys = {
      { "<tab>", false, mode = "n" }, -- <Tab> = NES-or-Oil (oil.lua)
      { "<c-.>", toggle_installed, mode = { "n", "t", "i", "x" }, desc = "Toggle AI CLI" },
      { "<leader>a", "", desc = "+ai", mode = { "n", "x" } },
      { "<leader>a<CR>", toggle_installed, desc = "Toggle AI CLI" },
      { "<leader>aA", toggle_installed, desc = "Toggle AI CLI" },
      { "<leader>aa", function() cli().toggle { name = "antigravity", focus = true } end, desc = "Toggle Antigravity (agy)" },
      { "<leader>aC", function() cli().toggle { name = "claude", focus = true } end, desc = "Toggle Claude" },
      { "<leader>ac", function() cli().toggle { name = "copilot", focus = true } end, desc = "Toggle Copilot CLI" },
      { "<leader>ag", function() cli().toggle { name = "gemini", focus = true } end, desc = "Toggle Gemini" },
      { "<leader>aO", function() cli().toggle { name = "opencode", focus = true } end, desc = "Toggle OpenCode" },
      { "<leader>as", function() cli().select { filter = { installed = true } } end, desc = "Select an AI CLI" },
      { "<leader>ad", function() cli().close() end, desc = "Detach AI CLI" },
      { "<leader>at", function() cli().send { msg = "{this}" } end, mode = { "n", "x" }, desc = "Send This to AI CLI" },
      { "<leader>af", function() cli().send { msg = "{file}" } end, desc = "Send File to AI CLI" },
      { "<leader>av", function() cli().send { msg = "{selection}" } end, mode = "x", desc = "Send Selection to AI CLI" },
      { "<leader>ap", function() cli().prompt() end, mode = { "n", "x" }, desc = "Send Prompt to AI CLI" },
      {
        "<leader>al",
        function()
          vim.lsp.enable("copilot", not vim.lsp.is_enabled "copilot")
          vim.notify("Copilot LSP " .. (vim.lsp.is_enabled "copilot" and "enabled" or "disabled"))
        end,
        desc = "Toggle Copilot LSP",
      },
      {
        "<leader>aP",
        function()
          Snacks.picker.files { cmd = "rg", ignored = true, auto_confirm = true, args = { "-g", "PLAN.md", "-g", "PLAN.*.md" } }
        end,
        desc = "Select an agent plan",
      },
      {
        "<M-CR>",
        function()
          if vim.lsp.inline_completion and vim.lsp.inline_completion.get() then return end
          return "<M-CR>"
        end,
        mode = "i",
        expr = true,
        desc = "Accept inline completion",
      },
    },
    init = function()
      -- sidekick CLIs receive <Esc> themselves: <Esc> goes to the CLI, <Esc><Esc> = terminal normal mode
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kraxli_sidekick_esc", { clear = true }),
        pattern = "sidekick_terminal",
        desc = "sidekick CLI: <Esc> to the CLI, <Esc><Esc> normal mode",
        callback = function(args) require("kraxli.term").double_esc(args.buf) end,
      })
    end,
  },
  {
    "mason-org/mason.nvim",
    opts = { ensure_installed = { "copilot-language-server" } },
  },
}
