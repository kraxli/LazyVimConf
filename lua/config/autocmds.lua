-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- ONLY plugin-free autocmds live here; plugin-specific ones are in lua/plugins/*.lua.

local kos = require "kraxli.os"
local function augroup(name) return vim.api.nvim_create_augroup("kraxli_" .. name, { clear = true }) end
local autocmd = vim.api.nvim_create_autocmd

-- spell languages for text-like files (LazyVim's lazyvim_wrap_spell sets wrap + spell)
autocmd("FileType", {
  group = augroup "text_spell",
  pattern = { "gitcommit", "markdown", "markdown.*", "text", "plaintex", "quarto" },
  desc = "spelllang de_ch,en (Swiss German) for text documents",
  callback = function() vim.opt_local.spelllang = "de_ch,en" end,
})

-- enter insert mode in terminals
autocmd({ "BufWinEnter", "WinEnter", "TermOpen" }, {
  group = augroup "term_insert",
  pattern = "term://*",
  desc = "Enter terminal in insert mode",
  command = "startinsert",
})

-- extra close keys in special buffers
autocmd("FileType", {
  group = augroup "special_close",
  pattern = { "qf", "help", "man", "rdoc", "OverseerOutput" },
  desc = "C / <C-q> close special buffers",
  callback = function(ev)
    vim.keymap.set("n", "C", "<cmd>bd!<CR>", { buffer = ev.buf, desc = "Terminate" })
    vim.keymap.set("n", "<C-q>", "<cmd>quit!<CR>", { buffer = ev.buf, desc = "Close" })
    vim.keymap.set("i", "<C-q>", "<esc><cmd>quit!<CR>", { buffer = ev.buf, desc = "Close" })
  end,
})
autocmd("TermOpen", {
  group = augroup "term_close",
  desc = "C / <C-q> close terminal buffers",
  callback = function(ev)
    vim.keymap.set("n", "C", "<cmd>bd!<CR>", { buffer = ev.buf, desc = "Terminate" })
    vim.keymap.set("n", "<C-q>", "<cmd>quit!<CR>", { buffer = ev.buf, desc = "Close terminal" })
  end,
})

-- clean the visidata parquet cache when a terminal closes
autocmd("TermClose", {
  group = augroup "vd_cache",
  desc = "Clear visidata cache",
  callback = function()
    if kos.is_win then
      os.execute('powershell -Command "Remove-Item -Path \'' .. dir_vd_temp .. '*.*\' -Recurse -Force"')
    else
      os.execute("rm -rf " .. dir_vd_temp .. "*")
    end
  end,
})

-- markdown / text / tex helpers
autocmd("FileType", {
  group = augroup "text_files",
  pattern = { "markdown", "tex", "text", "org", "quarto" },
  desc = "Pandoc commands and header promote/demote",
  callback = function(ev)
    local utils = function() return require "kraxli.utils" end
    for name, ext in pairs { Pandoc2Docx = "docx", Pandoc2Html = "html", Pandoc2Pdf = "pdf" } do
      vim.api.nvim_buf_create_user_command(ev.buf, name, function() utils().pandoc2(ext) end, { desc = "pandoc → " .. ext })
    end
    vim.keymap.set("n", "<leader>zh", function() require("kraxli.markdown").header_promote() end, { buffer = ev.buf, desc = "Header promote" })
    vim.keymap.set("n", "<leader>zH", function() require("kraxli.markdown").header_demote() end, { buffer = ev.buf, desc = "Header demote" })
  end,
})

-- no diagnostics in prose buffers (buffer-scoped; the old version toggled them globally)
autocmd({ "FileType", "BufWinEnter" }, {
  group = augroup "prose_diagnostics",
  desc = "Disable diagnostics in prose buffers",
  callback = function(ev)
    if vim.tbl_contains({ "markdown", "org", "tex", "text" }, vim.bo[ev.buf].filetype) then
      vim.diagnostic.enable(false, { bufnr = ev.buf })
    end
  end,
})

-- Project cwd (single owner; replaces AstroNvim rooter.autochdir and project.nvim):
-- on entering a real file, cd to its project root (same rules as LazyVim's pickers/terminals,
-- vim.g.root_spec). Skips special buffers, URLs (oil://, term://, fugitive://), files outside a
-- project (root = $HOME or /), and no-op changes. vim.fn.chdir respects tab-local dirs set by
-- the projects picker (<leader>fp), so both work together.
autocmd("BufEnter", {
  group = augroup "autochdir",
  desc = "Change cwd to the project root",
  callback = function(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    if vim.bo[ev.buf].buftype ~= "" or name == "" or name:match "^%a[%w+.-]*://" then return end
    local ok, root = pcall(LazyVim.root, { buf = ev.buf })
    if not ok or not root or root == "" or vim.fn.isdirectory(root) == 0 then return end
    root = vim.fs.normalize(root)
    if root == vim.fs.normalize(vim.env.HOME or "") or root == "/" then return end
    if root ~= vim.fs.normalize(vim.fn.getcwd()) then vim.fn.chdir(root) end
  end,
})

-- Copy / paste in the command-line window (q: / c:), like <C-c> = yank in visual mode elsewhere.
-- <C-c> replaces the built-in one there ("continue on the command line with this line") in normal/visual
-- mode; insert mode keeps it. Normal mode copies the command under the cursor without the line break.
-- <C-v> pastes (replaces visual-block / insert-literal there; <C-q> still does both).
autocmd("CmdwinEnter", {
  group = augroup "cmdwin_copy",
  desc = "<C-c> copies / <C-v> pastes in the command-line window",
  callback = function(ev)
    vim.keymap.set("n", "<C-c>", function() require("kraxli.utils").copy(vim.api.nvim_get_current_line()) end,
      { buffer = ev.buf, desc = "Copy command" })
    vim.keymap.set("x", "<C-c>", "y", { buffer = ev.buf, desc = "Copy selection" })
    vim.keymap.set("n", "<C-v>", "p", { buffer = ev.buf, desc = "Paste" })
    vim.keymap.set("x", "<C-v>", "P", { buffer = ev.buf, desc = "Paste over selection" })
    vim.keymap.set("i", "<C-v>", '<C-r><C-o>"', { buffer = ev.buf, desc = "Paste" })
  end,
})

-- done list items (`- [x] …`) italic and faded in markdown / text / org (decoration provider; user request)
require("kraxli.done_items").setup()
