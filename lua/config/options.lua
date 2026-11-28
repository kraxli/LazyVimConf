-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Ported from the AstroNvim config (see CLAUDE.md / DEVIATIONS.md).

-- kraxli's personal settings (globals dirGdrive, dirPkd, vim.g.dirPkd, ...)
pcall(require, "user.settings")
dir_vd_temp = "~/.vd_temp/" -- from global_vars.lua (used by visidata helpers)

local kos = require "kraxli.os"

-- globals ---------------------------------------------------------------------
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"
vim.g.autoformat = false
vim.g.lazyvim_picker = "snacks"
vim.g.ai_cmp = false
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.root_spec = {
  { ".git", "pyproject.toml", "uv.lock", ".gitignore", "_darcs", ".hg", ".bzr", ".svn" },
  "lsp",
  { "lua", "Makefile", "package.json" },
}
vim.g.root_lsp_ignore = { "copilot", "julials" }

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
opt.swapfile = false
opt.wrap = true
opt.relativenumber = false
opt.splitkeep = "screen"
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

-- filetypes -------------------------------------------------------------------
local function yaml_ft(_, bufnr)
  local buf_text = table.concat(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), "\n")
  if vim.regex("AWSTemplateFormatVersion:"):match_str(buf_text) then
    return "yaml.cfn"
  else
    return "yaml"
  end
end

vim.filetype.add {
  extension = {
    mdx = "markdown.mdx",
    nf = "nextflow",
    ["nf.test"] = "nextflow",
    qmd = "quarto",
    rmd = "quarto",
    Rmd = "quarto",
    yaml = yaml_ft,
    yml = yaml_ft,
    j2 = "jinja",
    jinja2 = "jinja",
    jinja = "jinja",
  },
  filename = {
    ["docker-compose.yaml"] = "yaml.docker-compose",
    ["docker-compose.yml"] = "yaml.docker-compose",
  },
  pattern = {
    ["%.env%.[%w_.-]+"] = { "sh", { priority = 10 } }, -- beat the builtin "env" filetype
    [".*%.pkr.*%.hcl"] = "hcl.packer",
    [".*/kitty/.+%.conf"] = "bash",
    ["/tmp/neomutt.*"] = "markdown",
    [".*/defaults/.*%.ya?ml"] = "yaml.ansible",
    [".*/host_vars/.*%.ya?ml"] = "yaml.ansible",
    [".*/group_vars/.*%.ya?ml"] = "yaml.ansible",
    [".*/group_vars/.*/.*%.ya?ml"] = "yaml.ansible",
    [".*/playbook.*%.ya?ml"] = "yaml.ansible",
    [".*/playbooks/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
    [".*/tasks/.*%.ya?ml"] = "yaml.ansible",
    [".*/molecule/.*%.ya?ml"] = "yaml.ansible",
  },
}
