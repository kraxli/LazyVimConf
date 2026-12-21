-- codecompanion.nvim (chat in a buffer, inline edits) next to sidekick (CLI agents in a terminal).
-- Same second letter = same action: sidekick <leader>a…, codecompanion <leader>C… (DEVIATIONS.md).
-- Adapter: codecompanion's default (copilot) for chat, inline and cmd.
local cc = function() return require "codecompanion" end

--- The last chat, or a new empty one (without the visual selection).
local function current_chat() return cc().last_chat() or cc().chat { stop_context_insertion = true } end

--- Share the whole current buffer with the chat (what the chat's /buffer does after its picker).
local function add_buffer()
  local buf = vim.api.nvim_get_current_buf()
  local path = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype ~= "" or path == "" then
    return vim.notify("Not a file buffer", vim.log.levels.WARN, { title = "CodeCompanion" })
  end
  local chat = current_chat()
  if not chat then return end
  require("codecompanion.interactions.shared.slash_commands.buffer")
    .new({ Chat = chat, config = require("codecompanion.config").interactions.chat.slash_commands.buffer, context = {} })
    :output { bufnr = buf, name = vim.fn.bufname(buf), path = path }
  chat.ui:open()
end

--- New chat, then pick its adapter and model (= `ga` in the chat).
local function select_adapter()
  local chat = cc().chat()
  if chat then require("codecompanion.interactions.chat.keymaps").change_adapter.callback(chat) end
end

local function close_chat()
  local chat = cc().last_chat()
  if chat then chat:close() end
end

return {
  {
    "olimorris/codecompanion.nvim",
    dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
    cmd = {
      "CodeCompanion",
      "CodeCompanionActions",
      "CodeCompanionChat",
      "CodeCompanionCLI",
      "CodeCompanionCmd",
      "CodeCompanionCodeReview",
    },
    opts = {
      interactions = {
        chat = {
          keymaps = {
            -- q hides (it closes buffers elsewhere), <C-c> stops; closing = <leader>Cd
            hide = { modes = { n = "q" }, callback = function(chat) chat.ui:hide() end, description = "Hide the chat" },
            stop = { modes = { n = "<C-c>" } },
            close = false,
          },
        },
      },
    },
    config = function(_, opts)
      require("codecompanion").setup(opts)
      require("kraxli.ai_guard").setup_codecompanion() -- no files on vim.g.kraxli_ai_ignore
    end,
    -- stylua: ignore
    keys = {
      { "<leader>C", "", desc = "+codecompanion", mode = { "n", "x" } },
      { "<c-,>", function() cc().toggle_chat() end, mode = { "n", "t", "i", "x" }, desc = "Toggle AI chat" },
      { "<leader>C<CR>", function() cc().toggle_chat() end, desc = "Toggle AI chat" },
      { "<leader>Cn", function() cc().chat() end, desc = "New AI chat" },
      { "<leader>Cs", select_adapter, desc = "New AI chat: select adapter/model" },
      { "<leader>Cd", close_chat, desc = "Close AI chat" },
      -- `Add` reads the '<,'> marks, so normal mode selects the line first
      { "<leader>Ct", "V:CodeCompanionChat Add<cr>", desc = "Add line to AI chat", silent = true },
      { "<leader>Ct", ":CodeCompanionChat Add<cr>", mode = "x", desc = "Add This to AI chat", silent = true },
      { "<leader>Cv", ":CodeCompanionChat Add<cr>", mode = "x", desc = "Add Selection to AI chat", silent = true },
      { "<leader>Cf", add_buffer, desc = "Add File to AI chat" },
      { "<leader>Cp", "<cmd>CodeCompanionActions<cr>", desc = "AI action palette" },
      { "<leader>Cp", ":CodeCompanionActions<cr>", mode = "x", desc = "AI action palette", silent = true },
      { "<leader>Ci", "<cmd>CodeCompanion<cr>", desc = "AI inline edit" },
      { "<leader>Ci", ":CodeCompanion<cr>", mode = "x", desc = "AI inline edit", silent = true },
      { "<leader>C:", ":CodeCompanionCmd ", desc = "AI: write a : command" },
    },
  },
}
