-- snacks.nvim: picker extras, terminals, spelling, image hover, dashboard (notifier: LazyVim defaults)
-- (old snacks.lua + snacksX.lua + terminal keys from astrocore/AstroNvim defaults)

local spell_opts = {
  finder = "vim_spelling",
  format = "text",
  layout = { preset = "vscode" },
  confirm = "item_action",
}
local spell = function() Snacks.picker.spelling(spell_opts) end
local term = function(position)
  return function() Snacks.terminal(nil, { cwd = LazyVim.root(), win = { position = position } }) end
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = { enabled = true },
      indent = { enabled = false },
      picker = {
        sources = {
          -- <leader>fp (LazyVim): same project markers as vim.g.root_spec / the autochdir autocmd
          projects = {
            patterns = { ".git", "pyproject.toml", "uv.lock", "_darcs", ".hg", ".bzr", ".svn", "Makefile", "package.json" },
          },
        },
        win = {
          preview = { wo = { number = false, relativenumber = false, signcolumn = "no", foldcolumn = "0" } },
        },
      },
      -- let the global `t` <Esc> map switch to normal mode (no double-Esc)
      terminal = { win = { keys = { term_normal = false } } },
    },
    -- stylua: ignore
    keys = {
      -- LazyVim keys moved elsewhere
      { "<leader>.", false }, -- <leader>. = set cwd (keymaps.lua)
      { "<leader>S", false }, -- <leader>S = sessions (persistence.lua)
      { "<leader>n", false }, -- <leader>n = new file (keymaps.lua)
      { "<leader>bs", function() Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
      { "<leader>bS", function() Snacks.scratch.select() end, desc = "Select Scratch Buffer" },
      -- find
      { "<leader>fn", function() Snacks.picker.notifications() end, desc = "Notification History" },
      { "<leader>fj", function() Snacks.picker.jumps() end, desc = "Jump list" },
      { "<leader>fw", function() Snacks.picker.grep() end, desc = "Find words" }, -- AstroNvim default (grep in cwd)
      { "<leader>fs", spell, desc = "Spell suggestions" },
      { "<leader>f/", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
      { "<leader>fu", function() Snacks.picker.resume() end, desc = "Resume last" },
      { "<leader>fx", function() Snacks.picker.resume() end, desc = "Resume last" },
      { "<leader>fo", function() Snacks.picker.smart() end, desc = "Find buffers/recent/files" },
      { "<leader>ft", function() require("kraxli.term").pick() end, desc = "Terminals" },
      { "<leader>fS", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
      { "<leader>b.", function() Snacks.picker.buffers() end, desc = "Buffers list" },
      { "<leader>bf", function() Snacks.picker.buffers() end, desc = "Buffers list" },
      -- spelling
      { "z=", spell, desc = "Spell suggestions" },
      { "=z", spell, desc = "Spell suggestions" },
      { "]z", function() vim.cmd "normal! ]S" spell() end, desc = "Next spell suggestions" },
      { "[z", function() vim.cmd "normal! [S" spell() end, desc = "Previous spell suggestions" },
      -- words also in terminal mode
      { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Next Reference", mode = { "n", "t" } },
      { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Prev Reference", mode = { "n", "t" } },
      -- image hover
      {
        "<leader>i",
        function()
          local image = require "snacks.image"
          image.doc.hover_close()
          image.hover()
          vim.api.nvim_create_autocmd("CursorMoved", {
            once = true,
            group = vim.api.nvim_create_augroup("snacks_image_cleanup", { clear = true }),
            callback = function() image.doc.hover_close() end,
          })
        end,
        desc = "Hover image",
      },
      -- insert: delete buffer (old snacksX; shadows native i_CTRL-D)
      { "<C-D>", function() Snacks.bufdelete() end, mode = "i", desc = "Delete Buffer" },
      -- terminals (<leader>t group)
      { "<leader>t", "", desc = "+terminal" },
      { "<leader>tf", term "float", desc = "Terminal float" },
      { "<leader>th", term "bottom", desc = "Terminal horizontal" },
      { "<leader>tv", term "right", desc = "Terminal vertical" },
      { "<leader>tl", function() Snacks.lazygit({ cwd = LazyVim.root.git() }) end, desc = "Lazygit" },
      {
        "<leader>tP",
        function()
          local ipython = vim.fn.executable "ipython" == 1 and "ipython" or vim.fn.executable "ipython3" == 1 and "ipython3"
          if ipython then
            require("kraxli.term").toggle(ipython .. " --pylab -i --no-autoindent", { direction = "float", count = vim.api.nvim_get_current_buf() })
          end
        end,
        desc = "ToggleTerm ipython",
      },
      { "<C-'>", function() Snacks.terminal.toggle(nil, { cwd = LazyVim.root() }) end, mode = { "n", "t" }, desc = "Toggle terminal" },
    },
    init = function()
      -- q closes normal file buffers (old autocmdsX auto_bufdelete); special buffers keep LazyVim's close_with_q
      vim.api.nvim_create_autocmd("BufWinEnter", {
        group = vim.api.nvim_create_augroup("kraxli_q_close", { clear = true }),
        desc = "q deletes the buffer",
        callback = function(ev)
          if vim.bo[ev.buf].buftype == "" then
            vim.keymap.set("n", "q", function() Snacks.bufdelete() end, { buffer = ev.buf, desc = "Delete buffer" })
          end
        end,
      })
      -- lazygit handles <Esc> itself
      vim.api.nvim_create_autocmd("TermOpen", {
        group = vim.api.nvim_create_augroup("kraxli_lazygit_esc", { clear = true }),
        desc = "Pass <Esc> through to lazygit",
        callback = function(ev)
          if vim.api.nvim_buf_get_name(ev.buf):find("lazygit", 1, true) then
            vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = ev.buf, nowait = true, desc = "Send <Esc> to lazygit" })
          end
        end,
      })
    end,
  },
  {
    "folke/which-key.nvim",
    -- popup navigation: Down/<C-j> + Up/<C-k> scroll, Left/<C-h> back (lua/kraxli/whichkey.lua)
    init = function()
      LazyVim.on_load("which-key.nvim", function() require("kraxli.whichkey").setup() end)
    end,
    opts = {
      plugins = { spelling = { enabled = false } }, -- z= uses the snacks picker
      spec = {
        { "<leader>p", group = "packages" },
        { "<leader>y", group = "yank" },
        { "<leader>z", group = "notes / text" },
        { "<leader>l", group = "lsp" },
        { "<leader>S", group = "sessions" },
        -- fix group labels from LazyVim/extras whose keys moved (see DEVIATIONS)
        { "<leader>o", group = "orgmode" }, -- overseer extra labels it "overseer" (overseer is on <leader>m)
        { "<leader>q", group = "quarto / quit" }, -- LazyVim: "quit/session"
        { "<leader>m", group = "overseer" },
      },
    },
  },
}
