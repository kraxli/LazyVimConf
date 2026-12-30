-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
--
-- ONLY plugin-free mappings and overrides of LazyVim *core* keymaps live here.
-- Plugin-specific mappings are defined in the plugin's file in lua/plugins/ (see CLAUDE.md).

local map = vim.keymap.set
local del = function(modes, lhs) pcall(vim.keymap.del, modes, lhs) end
local utils = function() return require "kraxli.utils" end

pcall(function() require("kraxli.confirm_popup").setup() end) -- popup for "Save changes?" prompts

-- LazyVim core keymaps removed / moved --------------------------------------------
del({ "i", "x", "n", "s" }, "<C-s>") -- keep native i_CTRL-S signature help (old config)
del("n", "<leader>l") -- <leader>l stays free (Lazy -> <leader>pl)
-- (<leader>fn / <leader>ft are redefined in snacks.lua; LazyVim.safe_keymap_set then skips the core ones)
del("i", "<A-j>")
del("i", "<A-k>")

map("n", "<leader>pl", "<cmd>Lazy<cr>", { desc = "Lazy" })
map("n", "<leader>pu", function() require("lazy").update() end, { desc = "Lazy update" })
map("n", "<leader>pS", function() require("lazy").sync() end, { desc = "Lazy sync" })
map("n", "<leader>n", "<cmd>enew<cr>", { desc = "New File" })
map("n", "<leader>N", "<cmd>tabnew<cr>", { desc = "New Tab" })

-- autoformat toggles in the old order (uf = buffer, uF = global): keys swapped in options.lua

-- quit ------------------------------------------------------------------------------
map("n", "<leader>Q", function() require("kraxli.confirm_popup").quit_all() end, { desc = "Quit all" })

-- normal mode -------------------------------------------------------------------------
map("n", "q", "<nop>", { desc = "(disabled; Q records)" })
map("n", "Q", "q", { desc = "Record macro" })
map("n", "gQ", "@q", { desc = "Play macro q" })
-- `q:` -> ":" (old config) made `q` wait timeoutlen before closing a buffer;  history: <leader>:
-- map("n", "q:", ":", { desc = " line" })
map("n", "c:", "q:", { desc = "-line window" })
-- <C-c> on the  line (: / search) copies what is typed so far and keeps editing (default: abort;
-- <Esc> still aborts). <C-v> keeps the terminal's paste / literal insert.
map("c", "<C-c>", function() require("kraxli.utils").copy(vim.fn.getcmdline()) end, { desc = "Copy  line" })
-- literal search by default ('magic' stays on; user request, 2026-12-28): / and ? start with \M (nomagic), and
-- so does the pattern of :s/, :%s/, :'<,'>s/. \M: only ^ $ and \ are special, everything else is literal unless
-- escaped (\. any character, \* repeat, \[ \] set); delete the \M for a regex search
map("n", "/", "/\\M", { desc = "Search forward (literal)" })
map("n", "?", "?\\M", { desc = "Search backward (literal)" })
map("c", "/", function()
  if vim.fn.getcmdtype() == ":" and vim.fn.getcmdline():match("^['<>%d,$%%]*s$") then return "/\\M" end
  return "/"
end, { expr = true, desc = "Literal :s pattern" })
map("n", "X", "<nop>") -- old effective behaviour (see DEVIATIONS.md)
map("n", "-", "<C-x>", { desc = "Decrement number" })
map("n", "+", "<C-a>", { desc = "Increment number" })
map("x", "-", "g<C-x>", { desc = "Decrement number" })
map("x", "+", "g<C-a>", { desc = "Increment number" })
map("n", "diw", "diwx", { desc = "Delete word and space" })
map({ "n", "i" }, "<M-Right>", "<C-i>", { desc = "Move to next position" })
map({ "n", "i" }, "<M-Left>", "<C-o>", { desc = "Move to previous position" })
-- <BS> / <S-BS> = previous / next position: removed (user request, 2026-12-27; <BS> = Vim's default, left)
-- map("n", "<BS>", "<C-o>", { desc = "Move to previous position" })
-- map("n", "<S-BS>", "<C-i>", { desc = "Move to next position" })
-- like bash/zsh
map("i", "<M-BS>", "<C-w>", { desc = "Delete previous word" })
map("", "<F3>", function() utils().sys_app_open() end, { silent = true, desc = "Open with system app" })
map("n", "<F4>", '"=strftime("%Y-%m-%d")<CR>P', { desc = "Time stamp" })
map("i", "<F4>", '<C-R>=strftime("%Y-%m-%d")<CR>', { desc = "Time stamp" })
map("n", "<C-z>", "<cmd>undo<cr>", { desc = "Undo" })
map("n", "<leader>.", "<cmd>cd %:p:h<cr>", { desc = "Set CWD" })
map("n", "<leader><CR>", '<Esc>/<++><CR>"_c4l', { desc = "Next Template" })
map("n", "<leader>uo", "<C-w>o", { desc = "Only this window" })
map("n", "<leader>uv", "<cmd>vert split<cr>", { desc = "Vertical split" })

-- markdown emphasis (implemented directly, no surround plugin)
map("n", "zb", '"zciw**<C-r>z**<Esc>', { desc = "Bold word" })
map("n", "sb", '"zciw**<C-r>z**<Esc>', { desc = "Bold word" })
map("n", "zi", '"zciw_<C-r>z_<Esc>', { desc = "Italic word" })
map("x", "zb", '"zc**<C-r>z**<Esc>', { desc = "Bold selection" })
map("x", "sb", '"zc**<C-r>z**<Esc>', { desc = "Bold selection" })
map("x", "zi", '"zc_<C-r>z_<Esc>', { desc = "Italic selection" })

-- visual / insert -------------------------------------------------------------------------
map({ "v", "x" }, "<C-c>", 'y', { desc = "Yank" })
map({ "v", "x" }, "<C-C>", 'y', { desc = "Yank" })
-- <C-§> toggles comments like VS Code's Ctrl+/ (Swiss German keyboard; Neovim's gc, so every filetype;
-- the selection stays; same in AstroNvim). Only arrives if the terminal sends Ctrl+§ as its own key.
map("n", "<C-§>", "gcc", { remap = true, desc = "Toggle comment" })
map("x", "<C-§>", "gcgv", { remap = true, desc = "Toggle comment (keep selection)" })
map("i", "<C-§>", "<C-o>gcc", { remap = true, desc = "Toggle comment" })
-- AstroNvim keys (user request): indent the selection and keep it (visual only, not select mode, so
-- snippet jumps on <Tab> stay); <C-arrows> switch to block selection and extend it
map("x", "<Tab>", ">gv", { desc = "Indent line" })
map("x", "<S-Tab>", "<gv", { desc = "Unindent line" })
for key, dir in pairs { ["<C-Down>"] = "j", ["<C-Up>"] = "k", ["<C-Left>"] = "h", ["<C-Right>"] = "l" } do
  map("x", key, function() return (vim.fn.mode() == "\22" and "" or "<C-v>") .. dir end, { expr = true, desc = "Block select " .. ({ j = "down", k = "up", h = "left", l = "right" })[dir] })
end
-- terminal: <C-BS> = terminal normal mode (AstroNvim key; needs a terminal that sends <C-BS>, e.g. kitty)
map("t", "<C-BS>", "<C-\\><C-n>", { desc = "Terminal normal mode" })
map("i", "jj", "<Esc>")
map("i", "jk", "<Esc>")
map("i", "<S-Tab>", "<C-V><Tab>", { desc = "Tab character" })

-- insert abbreviations
local abbrevs = {
  mktmpl = function() return "<++>" end,
  ldate = function() return os.date "%Y/%m/%d %H:%M:%S -" end,
  ndate = function() return os.date "%Y-%m-%d" end,
  xdate = function() return os.date "%m/%d/%y" end,
  fdate = function() return os.date "%B %d, %Y" end,
  Xdate = function() return os.date "%H:%M" end,
  Fdate = function() return os.date "%H:%M:%S" end,
}
for lhs, fn in pairs(abbrevs) do
  map("ia", lhs, fn, { expr = true, desc = "abbrev " .. lhs })
end

-- text objects: line (built in since nvim 0.13)
if vim.fn.has "nvim-0.13" == 0 then
  map({ "o", "x" }, "il", ":<C-u>normal! $v^<CR>", { silent = true, desc = "inside line" })
  map({ "o", "x" }, "al", ":<C-u>normal! V<CR>", { silent = true, desc = "around line" })
end

-- terminal mode ---------------------------------------------------------------------------
map("t", "<Esc>", "<C-\\><C-n>", { desc = "Terminal normal mode" })
map("t", "jj", "<C-\\><C-n>", { desc = "Terminal normal mode" })
map("t", "<C-n>", "<C-\\><C-n>", { desc = "Terminal normal mode" })
map("t", "<C-q>", "<C-\\><C-n>:q<CR>", { desc = "Terminal quit" })
map("t", "<C-x>", "<C-\\><C-n>:bd!<CR>", { desc = "Terminal delete" })

-- clipboard / whitespace -------------------------------------------------------------------
map("n", "<leader>ya", function() utils().copy_absolute_path() end, { silent = true, desc = "Yank absolute path" })
map("n", "<leader>yr", function() utils().copy_relative_path() end, { silent = true, desc = "Yank relative path" })
map("n", "<leader>uW", "<cmd>keeppatterns %substitute/\\s\\+$//e<CR>", { desc = "Clear postspace" })
map("n", "<leader>zw", "<cmd>keeppatterns %substitute/\\s\\+$//e<CR>", { desc = "Clear postspace" })
map("n", "<leader>zb", function() utils().insert_list_bullet() end, { desc = "Set bullet" })

-- register which-key ---------------------------------------------------------------------------
-- TODO: add "c:" to which-key (command history)

