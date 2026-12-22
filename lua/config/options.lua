-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Ported from the AstroNvim config (see CLAUDE.md / DEVIATIONS.md).

-- kraxli's personal settings (vim.g.dirPkd, vim.g.fileIds, vim.g.kraxli_ai_ignore, ...)
pcall(require, "user.settings")
dir_vd_temp = "~/.vd_temp/" -- from global_vars.lua (used by visidata helpers)

local kos = require "kraxli.os"

-- autoformat toggles in the AstroNvim order: <leader>uf = buffer, <leader>uF = global (LazyVim: the other
-- way round). LazyVim's keymaps.lua (runs after this file) maps them via snacks_toggle(); swapping the keys
-- here creates each toggle once, keymap and which-key label on the right key (no duplicate labels).
do
  local swap = { ["<leader>uf"] = "<leader>uF", ["<leader>uF"] = "<leader>uf" }
  local snacks_toggle = LazyVim.format.snacks_toggle
  LazyVim.format.snacks_toggle = function(...)
    local toggle = snacks_toggle(...)
    local map = toggle.map
    toggle.map = function(self, keys, opts) return map(self, swap[keys] or keys, opts) end
    return toggle
  end
end

-- globals ---------------------------------------------------------------------
vim.g.maplocalleader = "," -- user request (= AstroNvim; LazyVim default "\\")
vim.g.autoformat = false
vim.g.ai_cmp = false
-- <Tab> applies sidekick NES suggestions (normal + insert, LazyVim default); off: <Tab> = snippet / copilot / <Tab>,
-- NES via <leader>ae. Read on each <Tab>, so `:let g:kraxli_tab_nes = v:true` switches it at runtime.
vim.g.kraxli_tab_nes = false
-- command line: "classic" = at the bottom of the screen (like AstroNvim), "popup" = LazyVim's popup
vim.g.kraxli_cmdline = vim.g.kraxli_cmdline or "classic" -- or "popup"
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.root_spec = {
  { ".git", "pyproject.toml", "uv.lock", ".gitignore", "_darcs", ".hg", ".bzr", ".svn" },
  "lsp",
  { "lua", "Makefile", "package.json" },
}

-- python providers (raw.lua, both branches)
if kos.is_unix then
  vim.g.python_host_prog = "/usr/bin/python"
  vim.g.python3_host_prog = "/usr/bin/python3"
else
  vim.g.python3_host_prog = "C:/ProgramData/Anaconda3-5.2.0/python.exe"
end

-- options ---------------------------------------------------------------------
local opt = vim.opt
opt.conceallevel = 1
opt.list = true
opt.listchars = { tab = "│→", extends = "⟩", precedes = "⟨", trail = "·", nbsp = "␣" }
opt.showbreak = "↪ "
-- AstroNvim's fold icons (LazyVim: foldopen/foldclose = chevrons)
local icons = require "kraxli.icons"
opt.fillchars:append { foldopen = icons.FoldOpened, foldclose = icons.FoldClosed }
opt.cmdheight = 0 -- AstroNvim: no empty command-line row; it appears only while typing a command (LazyVim: 1)
opt.swapfile = false
opt.wrap = true
opt.relativenumber = false
opt.spellfile = vim.fn.stdpath "config" .. "/spell/en.utf-8.add"
opt.thesaurus = vim.fn.stdpath "config" .. "/spell/mthesaur.txt"
-- 'magic' stays at Neovim's default (on); the old `magic = false` was dropped on purpose.

-- Windows: PowerShell as shell (old init.lua)
if kos.is_win then
  local powershell_options = {
    shell = vim.fn.executable "pwsh" == 1 and "pwsh" or "powershell",
    shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command [Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.Encoding]::UTF8;",
    shellredir = "-RedirectStandardOutput %s -NoNewWindow -Wait",
    shellpipe = "2>&1 | Out-File -Encoding UTF8 %s; exit $LastExitCode",
    shellquote = "",
    shellxquote = "",
  }
  for option, value in pairs(powershell_options) do
    vim.opt[option] = value
  end
end

-- filetypes ---------------------------------------------------------------------
-- (Micah's ansible / packer / CloudFormation / neomutt / mdx / jinja / nextflow / kitty / .env rules were
-- dropped; Neovim detects kitty.conf and .env.* itself)
vim.filetype.add {
  extension = {
    qmd = "quarto",
    rmd = "quarto",
    Rmd = "quarto",
  },
  filename = {
    -- Neovim only says "yaml"; LazyVim's docker extra needs yaml.docker-compose
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
  },
}
