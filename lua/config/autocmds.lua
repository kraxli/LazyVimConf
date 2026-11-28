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
  desc = "spelllang de,en for text documents",
  callback = function() vim.opt_local.spelllang = "de,en" end,
})

-- enter insert mode in terminals
autocmd({ "BufWinEnter", "WinEnter", "TermOpen" }, {
  group = augroup "term_insert",
  pattern = "term://*",
  desc = "Enter terminal in insert mode",
  command = "startinsert",
})

-- q closes normal file buffers (special buffers: LazyVim's lazyvim_close_with_q)
autocmd("BufWinEnter", {
  group = augroup "q_close",
  desc = "q deletes the buffer",
  callback = function(ev)
    if vim.bo[ev.buf].buftype == "" then
      vim.keymap.set("n", "q", function() require("kraxli.astro").buffer.close(0) end, {
        buffer = ev.buf,
        desc = "Delete buffer",
      })
    end
  end,
})

-- extra close keys in special buffers
autocmd("FileType", {
  group = augroup "special_close",
  pattern = { "qf", "help", "man", "lspinfo", "nofile", "term", "rdoc", "OverseerOutput" },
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
    vim.keymap.set("n", "<leader>zh", "<cmd>call Header_promote()<CR>", { buffer = ev.buf, desc = "Header promote" })
    vim.keymap.set("n", "<leader>zH", "<cmd>call Header_demote()<CR>", { buffer = ev.buf, desc = "Header demote" })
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

-- hide inlay hints while typing
autocmd("InsertEnter", {
  group = augroup "inlay_insert",
  desc = "Disable inlay hints on insert",
  callback = function(ev)
    local filter = { bufnr = ev.buf }
    if vim.lsp.inlay_hint and vim.lsp.inlay_hint.is_enabled(filter) then
      vim.lsp.inlay_hint.enable(false, filter)
      autocmd("InsertLeave", {
        buffer = ev.buf,
        once = true,
        callback = function() vim.lsp.inlay_hint.enable(true, filter) end,
      })
    end
  end,
})

-- AstroNvim rooter.autochdir: cd to the project root of normal file buffers
autocmd("BufEnter", {
  group = augroup "autochdir",
  desc = "Change cwd to the project root",
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= "" or vim.api.nvim_buf_get_name(ev.buf) == "" then return end
    local ok, root = pcall(LazyVim.root, { buf = ev.buf })
    if ok and root and root ~= "" and vim.fn.isdirectory(root) == 1 and root ~= vim.fn.getcwd() then
      vim.fn.chdir(root)
    end
  end,
})
