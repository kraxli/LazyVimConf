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

--- Menu kind icon like AstroNvim's blink setup (mini.icons); falls back to blink's own ctx.kind_icon.
local function kind_icon(ctx)
  local icon, hl = ctx.kind_icon, ctx.kind_hl
  local ok, mini_icons = pcall(require, "mini.icons")
  if ok and _G.MiniIcons then
    local src = ctx.item.source_name
    if src == "LSP" then
      local i, h = mini_icons.get("lsp", ctx.kind or "")
      if i then
        icon = i
        if not (hl and hl:match "^HexColor") then hl = h end -- keep colour swatches (tailwind etc.)
      end
    elseif src == "Path" then
      icon, hl = mini_icons.get(ctx.kind == "Folder" and "directory" or "file", ctx.label)
    elseif src == "Snippets" then
      icon, hl = mini_icons.get("lsp", "snippet")
    end
  end
  return { text = icon .. ctx.icon_gap, highlight = hl }
end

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
      -- no markdown (LazyVim's ai.copilot extra enables it; = copilot.lua default, as in AstroNvim)
      filetypes = { markdown = false },
      -- never attach to files on vim.g.kraxli_ai_ignore (lua/user/settings.lua)
      should_attach = function(buf, name) return require("kraxli.ai_guard").copilot_should_attach(buf, name) end,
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

      opts.completion = opts.completion or {}
      opts.completion.ghost_text = { enabled = true }
      -- like the old AstroNvim setup: nothing preselected, so <CR> inserts a newline unless an item was
      -- picked (<Down>/<C-j>/<Tab>); moving through the list inserts the item (LazyVim: first item preselected)
      opts.completion.list = vim.tbl_deep_extend("force", opts.completion.list or {}, {
        selection = { preselect = false, auto_insert = true },
      })
      -- AstroNvim's menu icons: mini.icons glyphs/colours for LSP kinds, file/folder icons for paths,
      -- the mini.icons snippet icon for snippets; other sources keep LazyVim's kind icons
      opts.completion.menu = opts.completion.menu or {}
      opts.completion.menu.draw = opts.completion.menu.draw or {}
      opts.completion.menu.draw.components = vim.tbl_deep_extend("force", opts.completion.menu.draw.components or {}, {
        kind_icon = {
          text = function(ctx) return kind_icon(ctx).text end,
          highlight = function(ctx) return kind_icon(ctx).highlight end,
        },
      })

      opts.sources = opts.sources or {}
      opts.sources.default = opts.sources.default or {}
      for _, s in ipairs { "emoji", "latex", "pandoc" } do
        if not vim.tbl_contains(opts.sources.default, s) then table.insert(opts.sources.default, s) end
      end
      opts.sources.providers = vim.tbl_deep_extend("force", opts.sources.providers or {}, {
        path = { opts = { trailing_slash = false, show_hidden_files_by_default = true } },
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

      -- command line: LazyVim's cmdline completion (noice UI); only the keymaps come from the old config
      opts.cmdline = opts.cmdline or {}
      opts.cmdline.keymap = {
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
            -- inside the line: move the cursor (close the menu first); only at the end of the line
            -- <Right> completes: accept the ghost text, else show the menu and insert the first item
            if vim.fn.getcmdpos() <= #vim.fn.getcmdline() then
              if cmp.is_menu_visible() then cmp.hide() end
              return
            end
            if cmp.is_ghost_text_visible() and not cmp.is_menu_visible() then return cmp.accept() end
            return cmp.show_and_insert() or cmp.cancel()
          end,
          "fallback",
        },
      }
    end,
  },
}
