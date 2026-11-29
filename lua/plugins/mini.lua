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
        -- own snippets/<lang>.json once more after from_lang (which also reads friendly-snippets), so they
        -- override plugin snippets with the same prefix (e.g. `link` in markdown)
        function(context)
          local own = vim.fn.stdpath "config" .. "/snippets/" .. context.lang .. ".json"
          return vim.fn.filereadable(own) == 1 and mini_snippets.read_file(own) or nil
        end,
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
      -- web links in markdown / org (lua/kraxli/links.lua); URL from the clipboard when it holds one:
      --   ))            (insert, at the start of a word) link snippet: text, then URL
      --   <leader>zL    (visual) turn the selection into a link
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kraxli_web_links", { clear = true }),
        pattern = { "markdown", "org" },
        desc = "Web link snippet on )) and visual <leader>zL",
        callback = function(ev)
          local links = require "kraxli.links"
          -- no insert mapping (`)` would wait for 'timeoutlen'): replace the 2nd `)` as it is typed
          vim.api.nvim_create_autocmd("InsertCharPre", {
            group = vim.api.nvim_create_augroup("kraxli_web_links_" .. ev.buf, { clear = true }),
            buffer = ev.buf,
            callback = function()
              if vim.v.char ~= ")" then return end
              local before = vim.api.nvim_get_current_line():sub(1, vim.fn.col "." - 1)
              if not links.is_trigger(before) then return end
              vim.v.char = ""
              local ft = vim.bo[ev.buf].filetype
              vim.schedule(function()
                local row, col = unpack(vim.api.nvim_win_get_cursor(0))
                vim.api.nvim_buf_set_text(0, row - 1, col - 1, row - 1, col, {}) -- drop the first `)`
                vim.api.nvim_win_set_cursor(0, { row, col - 1 })
                require("mini.snippets").default_insert { body = links.body(ft, links.clipboard_url()) }
              end)
            end,
          })
          vim.keymap.set("x", "<leader>zL", function()
            vim.cmd "normal! \27" -- leave visual mode: sets '< and '>
            local s, e = vim.api.nvim_buf_get_mark(0, "<"), vim.api.nvim_buf_get_mark(0, ">")
            if s[1] ~= e[1] then return vim.notify("Select text on one line", vim.log.levels.WARN) end
            local line = vim.api.nvim_get_current_line()
            local e_col = math.min(#line, e[2] + #(vim.fn.strcharpart(line:sub(e[2] + 1), 0, 1))) -- end of last char
            local text = line:sub(s[2] + 1, e_col)
            local ft, url = vim.bo.filetype, links.clipboard_url()
            if url then
              vim.api.nvim_buf_set_text(0, s[1] - 1, s[2], s[1] - 1, e_col, { links.text(ft, url, text) })
              return
            end
            vim.api.nvim_buf_set_text(0, s[1] - 1, s[2], s[1] - 1, e_col, {})
            vim.api.nvim_win_set_cursor(0, { s[1], s[2] })
            vim.cmd(s[2] >= #vim.api.nvim_get_current_line() and "startinsert!" or "startinsert")
            vim.schedule(function() require("mini.snippets").default_insert { body = links.body(ft, nil, text) } end)
          end, { buffer = ev.buf, desc = "Web link from selection" })
        end,
      })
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
    init = function()
      -- no indent line in prose / outline files (user request)
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kraxli_indentscope", { clear = true }),
        pattern = { "org", "markdown" },
        desc = "No indent scope line in org / markdown",
        callback = function(ev) vim.b[ev.buf].miniindentscope_disable = true end,
      })
    end,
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
