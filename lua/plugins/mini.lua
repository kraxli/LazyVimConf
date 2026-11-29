-- mini.* plugins: surround (sa/sd/sr like the old vim-sandwich), move, snippets, icons, ai
return {
  {
    "nvim-mini/mini.surround",
    opts = {
      mappings = {
        add = "sa",
        delete = "sd",
        find = "sf",
        find_left = "sF",
        highlight = "sh",
        replace = "sr",
        update_n_lines = "sn",
      },
    },
  },
  {
    "nvim-mini/mini.move",
    opts = {
      mappings = {
        left = "<M-S-Left>",
        right = "<M-S-Right>",
        down = "<M-S-Down>",
        up = "<M-S-Up>",
        line_left = "<M-S-Left>",
        line_right = "<M-S-Right>",
        line_down = "<M-S-Down>",
        line_up = "<M-S-Up>",
      },
    },
  },
  {
    "nvim-mini/mini.snippets",
    opts = function(_, opts)
      local mini_snippets = require "mini.snippets"
      local gen_loader = mini_snippets.gen_loader
      local global = vim.fn.stdpath "config" .. "/snippets/global.json"
      local snippets = {}
      if vim.fn.filereadable(global) == 1 then table.insert(snippets, gen_loader.from_file(global)) end
      vim.list_extend(snippets, {
        gen_loader.from_lang(),
        gen_loader.from_file ".vscode/project.code-snippets",
        function(context)
          local rel_path = ".vscode/" .. context.lang .. ".code-snippets"
          return vim.fn.filereadable(rel_path) == 1 and mini_snippets.read_file(rel_path) or nil
        end,
      })
      opts.snippets = snippets
      opts.mappings = { expand = "", jump_next = "", jump_prev = "", stop = "" }
    end,
    init = function()
      -- stop all snippet sessions when going back to normal mode (old config)
      local snippet_mode_change
      local function stop_all_sessions()
        local ok, ms = pcall(require, "mini.snippets")
        while ok and ms.session.get(false) do
          ms.session.stop()
        end
        snippet_mode_change = nil
      end
      vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("kraxli_mini_snippets_stop", { clear = true }),
        pattern = "MiniSnippetsSessionStart",
        desc = "Stop snippet sessions when going to normal mode",
        callback = function()
          if not snippet_mode_change then
            snippet_mode_change =
              vim.api.nvim_create_autocmd("ModeChanged", { pattern = "*:n", once = true, callback = stop_all_sessions })
          end
        end,
      })
    end,
  },
  {
    "nvim-mini/mini.icons",
    opts = {
      file = {
        [".go-version"] = { glyph = "", hl = "MiniIconsBlue" },
        [".eslintrc.js"] = { glyph = "󰱺", hl = "MiniIconsYellow" },
        [".node-version"] = { glyph = "", hl = "MiniIconsGreen" },
        [".prettierrc"] = { glyph = "", hl = "MiniIconsPurple" },
        [".yarnrc.yml"] = { glyph = "", hl = "MiniIconsBlue" },
        ["eslint.config.js"] = { glyph = "󰱺", hl = "MiniIconsYellow" },
        ["package.json"] = { glyph = "", hl = "MiniIconsGreen" },
        ["tsconfig.json"] = { glyph = "", hl = "MiniIconsAzure" },
        ["tsconfig.build.json"] = { glyph = "", hl = "MiniIconsAzure" },
        ["yarn.lock"] = { glyph = "", hl = "MiniIconsBlue" },
      },
      filetype = {
        gotmpl = { glyph = "󰟓", hl = "MiniIconsGrey" },
      },
      lsp = { copilot = { glyph = "", hl = "MiniIconsAzure" } },
    },
  },
  {
    "nvim-mini/mini.indentscope", -- ui.mini-indentscope extra: thin scope line, drawn instantly
    opts = function(_, opts)
      opts.symbol = "▏" -- LazyVim uses "│"
      -- default: 100 ms delay + a growing animation (20 ms per line); draw immediately instead
      opts.draw = vim.tbl_extend("force", opts.draw or {}, {
        delay = 0,
        animation = require("mini.indentscope").gen_animation.none(),
      })
    end,
  },
  {
    "nvim-mini/mini.ai",
    opts = function(_, opts)
      -- `ak` / `ik`: treesitter block (old astrocore textobject)
      opts.custom_textobjects = opts.custom_textobjects or {}
      opts.custom_textobjects.k = require("mini.ai").gen_spec.treesitter { a = "@block.outer", i = "@block.inner" }
    end,
  },
}
