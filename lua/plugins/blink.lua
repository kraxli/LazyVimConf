-- blink.cmp + copilot.lua (old blink.lua / blinkX.lua / copilot-lua-cmpX.lua and extra sources)
local kos = require "kraxli.os"

local function copilot_action(action)
  return function()
    local ok, copilot = pcall(require, "copilot.suggestion")
    if ok and copilot.is_visible() then
      copilot[action]()
      return true -- doesn't run the next command
    end
  end
end

-- unused in the old config; kept for completeness
local function has_words_before()
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match "%s" == nil
end
local _ = has_words_before

local function git_per_filetype(opts, source)
  opts.sources = opts.sources or {}
  opts.sources.per_filetype = opts.sources.per_filetype or {}
  for _, ft in ipairs { "gitcommit", "octo", "NeogitCommitMessage" } do
    local list = opts.sources.per_filetype[ft] or {}
    if not vim.tbl_contains(list, source) then table.insert(list, source) end
    list.inherit_defaults = true
    opts.sources.per_filetype[ft] = list
  end
end

return {
  {
    "zbirenbaum/copilot.lua",
    opts = {
      panel = { enabled = false },
      suggestion = {
        enabled = true,
        auto_trigger = true,
        hide_during_completion = true,
        debounce = 15,
        trigger_on_accept = true,
        keymap = {
          accept = false,
          accept_word = "<M-w>",
          accept_line = "<M-l>",
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<C-]>",
          toggle_auto_trigger = false,
        },
      },
      nes = { enabled = false },
    },
  },
  {
    "saghen/blink.cmp",
    dependencies = {
      "moyiz/blink-emoji.nvim",
      "kdheepak/cmp-latex-symbols",
      "jmbuhr/cmp-pandoc-references",
      { "Kaiser-Yang/blink-cmp-git", dependencies = "nvim-lua/plenary.nvim" },
      "disrupted/blink-cmp-conventional-commits",
      { "saghen/blink.compat", version = "*", lazy = true, opts = {} },
    },
    opts = function(_, opts)
      opts.fuzzy = opts.fuzzy or {}
      opts.fuzzy.implementation = kos.is_win and "lua" or "prefer_rust"
      opts.fuzzy.prebuilt_binaries = opts.fuzzy.prebuilt_binaries or {}
      opts.fuzzy.prebuilt_binaries.extra_curl_args = kos.is_win and { "-k", "--insecure", "--ssl-no-revoke" } or {}

      opts.keymap = opts.keymap or {}
      opts.keymap["<C-k>"] = { "select_prev", "fallback" }
      opts.keymap["<C-j>"] = { "select_next", "fallback" }
      opts.keymap["<M-Down>"] = { copilot_action "next" }
      opts.keymap["<M-Up>"] = { copilot_action "prev" }
      opts.keymap["<M-w>"] = { copilot_action "accept_word" }
      opts.keymap["<M-j>"] = { copilot_action "accept_line", "select_next", "fallback" }
      opts.keymap["<M-k>"] = { copilot_action "dismiss", "select_prev", "fallback" }
      opts.keymap["<M-c>"] = { copilot_action "dismiss" }
      opts.keymap["<M-a>"] = { copilot_action "toggle_auto_trigger" }

      opts.signature = { enabled = true }
      opts.completion = opts.completion or {}
      opts.completion.ghost_text = { enabled = true }

      opts.sources = opts.sources or {}
      opts.sources.default = opts.sources.default or {}
      for _, s in ipairs { "emoji", "latex", "pandoc" } do
        if not vim.tbl_contains(opts.sources.default, s) then table.insert(opts.sources.default, s) end
      end
      opts.sources.providers = vim.tbl_deep_extend("force", opts.sources.providers or {}, {
        path = { opts = { trailing_slash = false, show_hidden_files_by_default = true } },
        cmdline = {
          min_keyword_length = function(ctx)
            if ctx.mode == "cmdline" and string.find(ctx.line, " ") == nil then return 2 end
            return 0
          end,
        },
        emoji = { name = "Emoji", module = "blink-emoji", min_keyword_length = 1, score_offset = -1 },
        latex = { name = "latex_symbols", module = "blink.compat.source", score_offset = -1 },
        pandoc = { name = "pandoc_references", module = "cmp-pandoc-references.blink", score_offset = 10 },
        git = { name = "Git", module = "blink-cmp-git", async = true, score_offset = 100 },
        conventional_commits = {
          name = "Conventional Commits",
          module = "blink-cmp-conventional-commits",
          score_offset = 100,
        },
      })
      git_per_filetype(opts, "git")
      git_per_filetype(opts, "conventional_commits")

      -- command line (very important: old blinkX cmdline behaviour)
      opts.cmdline = {
        enabled = true,
        completion = { menu = { auto_show = true }, ghost_text = { enabled = true } },
        keymap = {
          preset = "none",
          ["<Up>"] = { "select_prev", "fallback" },
          ["<C-k>"] = { "select_prev", "fallback" },
          ["<Down>"] = { "select_next", "fallback" },
          ["<C-j>"] = { "select_next", "fallback" },
          ["<Tab>"] = { "show", "accept", "fallback" },
          ["<Left>"] = { "cancel", "fallback" },
          ["<ESC>"] = { "cancel", "fallback" },
          ["<CR>"] = { "fallback" },
          ["<Right>"] = {
            function(cmp)
              if cmp.is_ghost_text_visible() and not cmp.is_menu_visible() then return cmp.accept() end
            end,
            "show_and_insert",
            "cancel",
          },
        },
      }
    end,
  },
}
