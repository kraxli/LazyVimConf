-- snacks.nvim: picker extras, terminals, spelling, image hover, dashboard (notifier: LazyVim defaults)
-- (old snacks.lua + snacksX.lua + terminal keys from astrocore/AstroNvim defaults)

local spell_opts = {
  finder = "vim_spelling",
  format = "text",
  layout = { preset = "vscode" },
  confirm = "item_action",
}
local spell = function() Snacks.picker.spelling(spell_opts) end

--- Picker action: copy the entries to the clipboard (one per line): a v/V range in the list window, else the
--- marked entries (<Tab>, <C-a>), else the entry under the cursor. snacks' own "yank" copies only the latter.
local function picker_copy(picker)
  local items = {}
  local mode = vim.fn.mode()
  if mode:find "^[vV\22]" and vim.api.nvim_get_current_buf() == picker.list.win.buf then
    vim.cmd("normal! " .. mode:sub(1, 1)) -- leave visual mode (sets '< and '>)
    local from, to = vim.fn.line "'<", vim.fn.line "'>"
    for row = math.min(from, to), math.max(from, to) do
      local it = picker.list:get(picker.list:row2idx(row))
      if it then items[#items + 1] = it end
    end
  else
    items = picker:selected { fallback = true }
  end
  local lines = {}
  for _, it in ipairs(items) do
    local v = type(it.data) == "string" and it.data or it.text
    if v then lines[#lines + 1] = v end
  end
  if #lines > 0 then require("kraxli.utils").copy(table.concat(lines, "\n")) end
end

--- Picker action (normal mode in the search field): jump into the list and start a v / V selection there
local function picker_visual(how)
  return function(picker)
    picker:focus "list"
    vim.cmd("normal! " .. how)
  end
end
--- <leader>tF / tH / tV: one terminal per position. Snacks identifies a terminal by cmd, cwd, env and count, so
--- without the env marker they would all toggle the same terminal in the position it was first opened in.
local term = function(position)
  return function()
    Snacks.terminal(nil, { cwd = LazyVim.root(), env = { KRAXLI_TERM = position }, win = { position = position } })
  end
end

--- <leader>tf / th / tv: one shared terminal for all positions (the first one opened by these keys). Hidden:
--- show it at the key's position; shown at that position: hide it; shown elsewhere: move it there.
local shared ---@type snacks.win?
local shared_term = function(position)
  return function()
    if not (shared and shared:buf_valid()) then
      shared = Snacks.terminal.open(nil, { cwd = LazyVim.root(), env = { KRAXLI_TERM = "shared" }, win = { position = position } })
      return
    end
    if shared:win_valid() then
      if shared.opts.position == position then return shared:hide() end
      shared:hide()
    end
    -- size like a new terminal at that position (snacks' "float" / "split" styles)
    local float = position == "float"
    shared.opts.position = position
    shared.opts.width, shared.opts.height = float and 0.9 or 0.4, float and 0.9 or 0.4
    shared.opts.wo.winbar = float and "" or "%{get(b:, 'term_title', '')}"
    shared:show()
    shared:focus()
  end
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = { enabled = true },
      indent = { enabled = false },
      picker = {
        actions = { kraxli_copy = picker_copy, kraxli_visual = picker_visual "v", kraxli_visual_line = picker_visual "V" },
        sources = {
          -- <leader>fp (LazyVim): same project markers as vim.g.root_spec / the autochdir autocmd
          projects = {
            patterns = { ".git", "pyproject.toml", "uv.lock", "_darcs", ".hg", ".bzr", ".svn", "Makefile", "package.json" },
          },
        },
        win = {
          -- copy instead of close (<Esc> still closes), like <C-c> = yank elsewhere:
          --   <C-c> / yy        copy the marked entries (<Tab>, <C-a>) or the one under the cursor
          --   v / V (normal)    jump into the list and select a range; then y / <C-c> copies it
          -- p/P (normal) paste into the search field as usual
          input = {
            keys = {
              ["<C-c>"] = { "kraxli_copy", mode = { "n", "i" } },
              ["yy"] = { "kraxli_copy", mode = "n" },
              ["v"] = { "kraxli_visual", mode = "n" },
              ["V"] = { "kraxli_visual_line", mode = "n" },
            },
          },
          list = {
            keys = {
              ["<C-c>"] = { "kraxli_copy", mode = { "n", "x" } },
              ["yy"] = "kraxli_copy",
              ["y"] = { "kraxli_copy", mode = "x" },
            },
          },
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
      { "<leader>h", function() Snacks.dashboard() end, desc = "Home screen (dashboard)" }, -- AstroNvim key
      { "<leader>bs", function() Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
      { "<leader>bS", function() Snacks.scratch.select() end, desc = "Select Scratch Buffer" },
      -- find
      { "<leader>fn", function() Snacks.picker.notifications() end, desc = "Notification History" },
      { "<leader>fj", function() Snacks.picker.jumps() end, desc = "Jump list" },
      -- user request: fw = <leader>sg (grep in root dir), fW = <leader>sG (grep in cwd)
      { "<leader>fw", LazyVim.pick("live_grep"), desc = "Find words (Root Dir)" },
      { "<leader>fW", LazyVim.pick("live_grep", { root = false }), desc = "Find words (cwd)" },
      -- user request: fc = commands (LazyVim: config files, moved to fC), fk = keymaps (also on sC / sk)
      { "<leader>fc", function() Snacks.picker.commands() end, desc = "Find commands" },
      { "<leader>fC", LazyVim.pick.config_files(), desc = "Find config file" },
      { "<leader>fk", function() Snacks.picker.keymaps() end, desc = "Find keymaps" },
      { "<leader>fs", spell, desc = "Spell suggestions" },
      { "<leader>f/", function() Snacks.picker.lines() end, desc = "Buffer Lines" },
      { "<leader>fx", function() Snacks.picker.resume() end, desc = "Resume last" },
      { "<leader>fo", function() Snacks.picker.smart() end, desc = "Find buffers/recent/files" },
      { "<leader>ft", function() require("kraxli.term").pick() end, desc = "Terminals" },
      { "<leader>fS", function() Snacks.picker.colorschemes() end, desc = "Colorschemes" },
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
      { "<leader>tf", shared_term "float", desc = "Terminal float (shared)" },
      { "<leader>th", shared_term "bottom", desc = "Terminal horizontal (shared)" },
      { "<leader>tv", shared_term "right", desc = "Terminal vertical (shared)" },
      { "<leader>tF", term "float", desc = "Terminal float (own)" },
      { "<leader>tH", term "bottom", desc = "Terminal horizontal (own)" },
      { "<leader>tV", term "right", desc = "Terminal vertical (own)" },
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
      -- <M-;> = the right-hand terminal of <leader>tV (replaces <C-'>; the user's terminal sends neither <C-'>
      -- nor <C-;>, a plain ";" then triggered flash's repeat; Alt keys arrive in every terminal)
      { "<M-;>", term "right", mode = { "n", "t" }, desc = "Toggle terminal (right)" },
      -- <F7> = LazyVim's <C-/> (terminal at the root dir, bottom; AstroNvim's key; debugger stop: <S-F5>)
      { "<F7>", function() Snacks.terminal(nil, { cwd = LazyVim.root() }) end, mode = { "n", "i" }, desc = "Terminal (Root Dir)" },
      { "<F7>", "<cmd>close<cr>", mode = "t", desc = "Hide Terminal" },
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
      -- lazygit handles <Esc> itself: <Esc> goes to lazygit, <Esc><Esc> = terminal normal mode
      vim.api.nvim_create_autocmd("TermOpen", {
        group = vim.api.nvim_create_augroup("kraxli_lazygit_esc", { clear = true }),
        desc = "lazygit: <Esc> to lazygit, <Esc><Esc> normal mode",
        callback = function(ev)
          if vim.api.nvim_buf_get_name(ev.buf):find("lazygit", 1, true) then require("kraxli.term").double_esc(ev.buf) end
        end,
      })
    end,
  },
  {
    "folke/which-key.nvim",
    -- popup cursor: Down/<C-j> + Up/<C-k> move, <CR>/<C-l> run, Left/<C-h> back (lua/kraxli/whichkey.lua)
    init = function()
      LazyVim.on_load("which-key.nvim", function() require("kraxli.whichkey").setup() end)
    end,
    opts = {
      plugins = { spelling = { enabled = false } }, -- z= uses the snacks picker
      -- popup after 300 ms (which-key default 200; same as the AstroNvim config; plugin popups like
      -- marks/registers stay instant). 50 ms made the popup flash on fast leader mappings like <leader>e.
      delay = function(ctx) return ctx.plugin and 0 or 300 end,
      spec = {
        { "<leader>p", group = "packages" },
        { "<leader>y", group = "yank" },
        { "<leader>z", group = "notes / text" },
        { "<leader>S", group = "sessions" },
      },
    },
  },
}
