# DEVIATIONS.md — differences from the AstroNvim config

Reference: `~/.config/nvim-reference-astro` (https://github.com/kraxli/AstroNvimUser).
This file lists every place where the LazyVim config intentionally behaves differently from the old
AstroNvim config. It also lists where LazyVim's own defaults were changed to keep the old behaviour.
Keep it in sync with `CLAUDE.md`.

Legend:
- **Moved**: same function, new key.
- **Changed**: different behaviour.
- **Dropped**: not carried over.
- **Fixed**: an old bug that was not replicated.
- [x] **LazyVim override**: a LazyVim default removed or changed in favour of the old behaviour.

## 1. Keymap conflicts resolved

| Key | AstroNvim (old) | LazyVim default | New behaviour | Type |
|---|---|---|---|---|
| `<leader>c` | close buffer (AstroNvim default) | code group | **code group** (LazyVim); close buffer = `q`, `<leader>bd`, `<C-D>` (insert) | Dropped |
| `<leader>C` | force close buffer | — | not mapped; use `<leader>bD` (LazyVim "delete buffer and window") or `:bd!` | Dropped |
| `<leader>w` | save (AstroNvim default) | windows group | **windows group** (LazyVim); save with `:w` / `W` / `ww` abbreviations | Dropped |
| `<leader>l` | LSP group | `:Lazy` | **free** (2026-12-23, user request: the AstroNvim-style `<leader>l` LSP group is removed, LazyVim's `<leader>c…` / `g…` LSP keys are used; new: `<leader>cu` references picker, `<leader>ch`/`cH` insert inlay hints, `<leader>cI` Conform info; LaTeX build/forward = vimtex `,ll`/`,lv`); Lazy on `<leader>pl` | LazyVim override + Moved |
| `<leader>q` | disabled; quarto prefix | quit / session group | **quarto prefix** (buffer-local); LazyVim `<leader>qq` Quit All kept (user decision 2026-11-29) | LazyVim override |
| `<leader>qs/qS/ql/qd` | — (AstroNvim sessions were `<leader>S*`) | persistence sessions | `<leader>Ss` / `SS` / `Sl` / `Sd` | Moved |
| `<leader>S` | sessions group (AstroNvim) | select scratch buffer | sessions; scratch select → `<leader>bS` | Moved |
| `<leader>.` | set cwd to file dir | toggle scratch buffer | set cwd (old); scratch toggle → `<leader>bs` | Moved |
| `<leader>n` | new file | notification history | new file (old); notification history → `<leader>fn` (AstroNvim default key for notifications) | Moved |
| `<leader>fn` | notifications | new file | notification history | LazyVim override |
| `<leader>ft` | terminal list | terminal (root dir) | terminal list (old); root terminal on `<leader>tf` | LazyVim override |
| `<leader>t*` | terminals (`tf`/`th`/`tv`/`tp`/`tP`; `tl` lazygit removed 2026-12-25, = `<leader>gg`) | neotest (test.core) | terminals (old) | LazyVim override |
| neotest keys | `<leader>T*` | `<leader>t*` | `<leader>T*` (old layout: `Tt` nearest, `Tf` file, `Tp` project, …). LazyVim-only actions (attach, run last, stop, watch) not mapped | Moved |
| `<leader>r*` | REPL prefix (iron / R / quarto) | refactoring.nvim | REPL (old); refactoring → `<leader>R*` | Moved |
| `<leader>o*` | orgmode prefix | overseer (`ow`, `oo`, `ot`) | orgmode (old); overseer on `<leader>m*` (old) | LazyVim override |
| `<leader>gG` | Neogit | lazygit (cwd) / gitui extra | **lazygit (cwd)** (LazyVim; user uses lazygit most); Neogit → **`<leader>gN`** (`<S-Tab>` and `<leader>gn` commit unchanged); `util.gitui` extra removed | Moved |
| `<leader>gB` | `:Git blame` (fugitive — not installed, so broken) | snacks git browse | git browse (LazyVim); blame via gitsigns `<leader>ghB` / `<leader>gb` | Fixed / Changed |
| `<leader>gI` / `<leader>gP` | snacks gh issues / PRs | snacks gh issues (all) / PRs (all) | LazyVim's (also `<leader>gi`, `<leader>gp` for open ones) | Changed (superset) |
| `<leader>br` / `<leader>bl` | move buffer left / right | close buffers right / left | move buffer (old); close right/left on `<leader>bR` / `<leader>bL` (old) | LazyVim override |
| `<leader>uf` / `<leader>uF` | buffer / global autoformat | global / buffer | buffer / global (old order) | LazyVim override |
| `<leader>E` | toggle focus neo-tree ↔ previous window | neo-tree (cwd) | toggle focus (old); cwd explorer on `<leader>fE` | LazyVim override |
| `<leader>aa` | toggle Antigravity | toggle sidekick CLI | Antigravity (old); toggle CLI on `<leader>a<CR>` / `<leader>aA` (old) | LazyVim override |
| `<C-.>` | toggle CLI (x, t, i) | focus CLI (n, t, i, x) | **toggle** CLI in n, t, i, x | Changed (normal mode added) |
| `<Tab>` (normal + insert) | NES jump/apply, else `:Oil` | NES jump/apply, else `<Tab>` | **no NES** while `vim.g.kraxli_tab_nes = false` (options.lua, default; NES via `<leader>ae`); `true` = LazyVim default; **no Oil** (user request) | Changed (option) |
| `<M-BS>` (normal) | — | — | toggle Oil (was `<C-Tab>`, which the terminal does not send; in oil buffers `<C-Tab>` still = close, `<Tab>` is no longer close) | Added (user request) |
| `<leader>O` (normal) | — | — | toggle Oil (same as `<M-BS>`) | Added (user request) |
| `<M-BS>` (normal / insert) | `<M-BS>` = previous position (`<C-o>`) | — | dropped in normal mode (previous / next position = `<M-Left>` / `<M-Right>`, `<C-o>` / `<C-i>`); insert `<M-BS>` = delete previous word (`<C-w>`, like bash/zsh) (user request) | Changed |
| `<C-s>` (i, n, x, s) | not mapped (native signature help kept on purpose) | save | **unmapped** again | LazyVim override |
| `<A-j>` / `<A-k>` (insert) | not mapped (blink copilot keys fall back to nothing) | move line | **unmapped in insert**; normal/visual line-move kept | LazyVim override |
| `s` / `S` (n, x, o) | free (vim-sandwich `sa`/`sd`/`sr` prefix) | flash jump / flash treesitter | `s*` = surround (mini.surround: `sa`, `sd`, `sr`, `sf`, `sF`, `sh`, `sn`); flash jump → `gs`, flash treesitter → `gS` | Moved |
| surround keys | `sa`/`sd`/`sr` (vim-sandwich) | `gsa`/`gsd`/`gsr`… (mini.surround) | `sa`/`sd`/`sr` via **mini.surround** (vim-sandwich not installed; sandwich-specific features such as `sdb`/`srb` auto-detection are gone) | Changed |
| `<leader>ss` | grug-far workspace | LSP symbols | LSP symbols (LazyVim); grug-far workspace on `<leader>sr` (LazyVim key) | Moved |
| `<leader>sw` | grug-far replace word | grep word | grep word (LazyVim); grug-far replace word → `<leader>sx` | Moved |
| `<leader>ss` (visual) | grug-far selection | — | `<leader>sr` (visual) | Moved |
| `<leader>se`, `<leader>sf`, `<leader>sS` (x) | grug-far filetype / file / within selection | free | unchanged (old) | — |
| `<leader>xq` / `<leader>xl` | quicker.nvim toggle | native qf/loclist toggle | quicker.nvim (old) | LazyVim override |
| `<leader>zt` | bullets/utils checkbox (and also telekasten toggle_todo, same key) | — | utils checkbox only. The old effective behaviour after a markdown file had loaded bullets; telekasten toggle stays on `<c-space>` | Fixed (duplicate removed) |
| `<leader>zB` | `utils.show_backlinks()` (function doesn't exist, so broken) | — | kept; `show_backlinks()` now implemented (telekasten backlinks) | Fixed |
| `<F7>` | dap terminate (user) **and** AstroNvim terminal toggle | — | terminal toggle in normal / insert / terminal mode (= `<C-/>`, terminal at the root dir; user decision 2026-12-25, same in AstroNvim); dap terminate on `<S-F5>` | Changed |
| `X` | astrocoreX sets `:x<CR>`, then raw.lua sets `<nop>` (loads later and wins) | — | `<nop>`, the old *effective* behaviour. **Open question:** if `:x` was intended, change it in keymaps.lua | Changed? |
| `q` in special buffers (help, qf, man, …) | `:quit!` | close window + delete buffer (`lazyvim_close_with_q`) | LazyVim's close_with_q (equivalent result, not duplicated). `C` and `<C-q>` extras kept | Changed (minor) |

### Conflicts found while implementing (detected by the tests / `:checkhealth which-key`)

| Key | Old / LazyVim | New behaviour | Type |
|---|---|---|---|
| `<leader>t*` (vim-table-mode defaults: `tm`, `tt`, `tfa`, `tdd`, …) | table-mode's default prefix `<leader>t` overlapped the terminal keys (`<leader>tf`, `<leader>td`) in the old config too | table-mode prefix **`<localleader>t`** (`,tm` toggle, `,tt` tableize, …) | Moved |
| `<leader>D` | LazyVim `lang.sql` maps it to "Toggle DBUI", clobbering the codediff `<leader>D` group | DBUI on **`<leader>Du`** | Moved (LazyVim override) |
| `<leader>rc/ra/rb/rA/rl/rs/rE` in quarto buffers | both iron and quarto mapped them (old winner: undefined autocmd order) | quarto runner keys win in quarto buffers; iron keeps the rest of `<leader>r*` | Fixed |
| insert `]]` | telekasten "insert link" was a **global** insert map (typing `]]` in any file, e.g. `a[b[1]]`, triggered it) | only in markdown / telekasten buffers | Fixed |

## 2. R.nvim keymaps (bare keys removed)

The old R hook mapped keys without a leader. In R buffers these shadowed core Vim commands, and the
insert-mode ones made typing `r` or `<Space>` wait for `timeoutlen`. All of them except `fa` already
had a `<leader>r…` twin. Removed:

| Old key | Mode | Action | Use instead |
|---|---|---|---|
| `fa` | n, v | RSendAllFun | **`<leader>rxa`** (new) |
| `fc` | n, v | RSendCurrentFun | `<leader>rxf` |
| `fd` | n, v | RDSendCurrentFun | `<leader>rxF` |
| `m` | n | RSendMotion (made marks unusable) | `<leader>rm` |
| `pp` | n | send paragraph | `<leader>rB` / `<leader>rxp` |
| `pd` | n | send paragraph & down | `<leader>rb` |
| `aa` | n | source file | `<leader>rf` |
| `ao` | n | show R out | `<leader>rO` |
| `r<Left>` / `r<Right>` | n | send left/right part of line | `<leader>rx<Left>` / `<leader>rx<Right>` |
| `r<Left>` / `r<Right>` | **i** | same | dropped |
| `<leader>rx<Left>` / `<leader>rx<Right>` | **i** | same (a leader map in insert mode delays every Space) | dropped |

**Kept** (intentional R typing shortcuts): insert `aa`, `ää`, `__`, `..`, `<m-->` → `<-`;
`<<`, `,,`, `<m-.>`, `<m-,>` → pipe.

Also: LazyVim's lang.r hook (`<Enter>` = send line & down, `x` `<Enter>` = send selection) is
**replaced** by the old hook (`<C-Enter>` / `<S-Enter>`).

## 3. Plugins replaced by a LazyVim equivalent

| Old plugin | Replacement | Notes |
|---|---|---|
| AstroNvim / astrocore / astroui / astrolsp | LazyVim | |
| heirline (statusline with clock, winbar breadcrumbs) | lualine (LazyVim; clock already in `lualine_z`) | no winbar breadcrumbs; oil winbar via oil's own `win_options.winbar` |
| aerial.nvim (`filter_kind` list) | outline.nvim (`editor.outline`, `<leader>cs`) | `<leader>lS` (AstroNvim's aerial key) was added again on user request and removed with the `<leader>l` group (2026-12-23) |
| vim-sandwich | mini.surround (`s*` mappings) | |
| codesettings.nvim | neoconf.nvim (`lsp.neoconf`) | both read `.vscode/settings.json`; neoconf also reads `.neoconf.json` |
| nvim-notify (timeout 0) | snacks notifier (timeout 1000, bottom-up) | the old nvim-notify was shadowed by snacks notifier anyway |
| toggleterm (`TermExec`, `toggle_term_cmd`) | `Snacks.terminal` via `lua/kraxli/term.lua` | affects visidata (iron, R `view_df`), `<leader>tP`, terminals, `utils.create_toggle_term` / `send_visual_lines_to_ipython*` |
| AstroNvim helper APIs (`astrocore.*`, `astrocore.buffer.*`, `astroui.*`) | direct LazyVim/Snacks/bufferline/Neovim calls; the last helpers were inlined into oil.lua and `lua/kraxli/astro.lua` was deleted (oil takes its icons from mini.icons, as it effectively did before) | heirline `astroui.status.*` not ported |
| `utils.execute` / `sys_app_open` OS-specific openers (`xdg-open`/`open`/`explorer`/`Start-Process`) | `vim.ui.open` | cross-platform; PowerShell branch only as fallback |
| overseer `strategy = "toggleterm"` | overseer default strategy | |
| vim-illuminate (LazyVim extra the user had enabled) | snacks.words | `]]`/`[[` unchanged |
| mini.diff (LazyVim extra) | gitsigns (old config) | |
| alpha (LazyVim extra) | snacks dashboard (old config) | |
| fzf-lua + telescope as LazyVim pickers | snacks picker (old config) | telescope stays installed only as a telekasten dependency |
| LuaSnip (LazyVim extra) | mini.snippets (old config) | |
| mini.files (LazyVim extra) | oil.nvim (old config) | |
| none-ls (LazyVim extra) | conform + nvim-lint | the old config explicitly disabled none-ls |
| SchemaStore spec, sqls.nvim, nvim-vtsls, clangd_extensions, metals | LazyVim lang extras / not needed | julia, coursier and clangd are not installed |
| noice.nvim | **kept enabled** (LazyVim default): LazyVim command line, messages and notifications per user decision; the old config had noice disabled | only the old cmdline keymaps are carried over (on blink cmdline) |
| AstroNvim rooter (`autochdir = true`) | LazyVim root detection + `kraxli_autochdir` BufEnter autocmd | same detector order; LazyVim itself never changes cwd |

## 4. Bugs in the old config that were fixed instead of replicated

| Where | Old behaviour | New behaviour |
|---|---|---|
| `autocmdsX.lua` `auto_diagnostics` | `vim.diagnostic.enable(bool)` without a filter toggled diagnostics **globally** whenever a prose buffer was shown | disabled per buffer (`{ bufnr = buf }`) |
| `mappingsX.lua` `c` `<Esc>` | rhs was the literal string `'lua function() … end'` (it would type that text) | removed; blink cmdline `<Esc>` = cancel / fallback |
| `iron-nvimX.lua` `<leader>rK` | `require('iron').core.close_repl` (missing `()`) | calls `close_repl()` |
| `iron-nvimX.lua` sh REPL | `if vim.fn.has "win64" then` (0 is truthy in Lua, so it always used powershell) | `== 1` check, so zsh on Linux |
| `quartoX.lua` `<leader>rE` | rhs was the string `"function() quarto.runner.run_all(true) end"` | real Lua callback |
| `writingX.lua` bullets | the raw `nmap o/O/gN/gD/gP` block applied **globally** after the first markdown file (`o`/`O` called bullets in every filetype, `gD` lost LSP declaration) | only `g:bullets_custom_mappings` (filetype-aware); `gD`/`gP` added to that list |
| `sidekick.lua` `<leader>as` | `filter = { intalled = true }` (typo, filter ignored) | `installed = true` |
| `sidekick.lua` | `cli.mux` was placed under astrocore opts (no effect) | set in sidekick opts (sidekickX already did) |
| `telekastenX.lua` | `pcall(require, "local.settings")` (module doesn't exist, so `home` was always `.`) | checks `user.settings` / `vim.g.dirPkd` |
| `utils.lua` | `astronvim.notify` / `astronvim.utils.notify` (AstroNvim v3 API) | `vim.notify` |
| `commands.lua` `KeyMaps` | calls a non-existent `utils#KeyMaps()` | dropped (use `<leader>sk`) |
| OS checks (`iron` sh REPL, `kraxli_vd_cache`, org `agenda_files`, overseer templates, `utils.getOs`) | `if vim.fn.has "unix" then` / `has "win64" then` / `has(...) and x or y` (0 is truthy in Lua, so these were always true) | all checks go through `kraxli.os` booleans. No change on Linux except the iron `sh` REPL, which now starts `zsh` instead of `powershell` |
| `raw.lua` `:Cd2Nvim` | `:cd g:dirNvim` changed to a literal directory named `g:dirNvim` | `chdir(stdpath("config"))` |
| `commands.lua` `:WordCount` | `feedkeys('gvg<c-g><esc>')` sent the text `<c-g>` literally | keys passed through `vim.keycode` |
| `writingX.lua` `:PreviewPick` | ran `:LivePreview pick` (plugin not installed) | dropped |
| `r-nvimX.lua` `:RSetWd` | global command, (re)created on every R buffer event | buffer-local in R buffers (same effect) |
| `mini-snippets.lua` | loader for `snippets/global.json`, which does not exist | only added if the file exists |
| `utils.show_absolute_path` | called by `:ShowPathAbs` but never defined | implemented (notify the absolute path) |
| `utils.show_backlinks` | called by `<leader>zB` but never defined | implemented (telekasten backlinks) |
| `utils.insert_list_bullet` | `luaeval('bullet')` read a nonexistent global, so it errored | inserts via `nvim_buf_set_text`, same cursor shift |
| `utils.remove_empty_lines` | `or` logic error kept whitespace-only lines | drops lines matching `^%s*$` |
| `utils.get_visual_range` / `get_visual_lines` | `normal :esc<CR> gv` was a no-op; `col_end` was lost inside a comment | leave visual mode properly; apply `col_end` |
| `utils.getOs` | `has "win64" or has "win32"` was always truthy | `== 1` checks |
| `utils.get_visual_selection`, `sys_app_open`, `execute` | leaked globals `selection`, `path`, `sys_app` | locals |
| `utils.openExplorer` | undefined `osKey`, used `<sfile>` | opens the current file's directory via `vim.ui.open` |
| `utils.cacheClean` | `vim.has` doesn't exist (errored); packer paths; unconfirmed `rm -rf` of the data dir | `vim.fn.has`, stdpath-based paths, confirmation popup first |
| `utils.quick_notification`, `better_search` | AstroNvim v3 `astronvim.notify` / `astronvim.utils.notify` | `vim.notify` |
| iron REPL helpers, `R_path`, `set_csv_app`, `file_path_gtd_actions` | globals in `_G` | module fields / locals |
| `<leader>ft` | `Snacks.terminal.list()` only returns a table, so the key did nothing | picker over open terminals (`kraxli.term.pick`) |
| `<F4>` (normal) | rhs `=strftime(...)<CR>P` (missing `"`; ran the `=` operator) | `"=strftime("%Y-%m-%d")<CR>P` |
| texlab `<leader>lB` / `<leader>lF` (removed 2026-12-23 with the `<leader>l` group; vimtex `,ll` / `,lv` instead) | called `:TexlabBuild` / `:TexlabForward` (lspconfig names them `:LspTexlab*`); an `after/lsp` `on_attach` would also replace lspconfig's, which creates those commands | `:LspTexlabBuild` / `:LspTexlabForward` via LazyVim `servers.texlab.keys`; `after/lsp/texlab.lua` keeps only settings |
| telekasten `<leader>zfd` | `find_dialy_notes` (typo, function doesn't exist) | `find_daily_notes` |
| telekasten `<leader>zx` | `:PasteImg` (no such command) | `:PasteImage` (img-clip) |
| auto-save `condition` | true for **any** buffer with a filetype, including oil (`acwrite`) and other special buffers | only normal file buffers (filetype set and `buftype == ""`) |
| `<leader>tf` / `th` / `tv` (2026-12-23/24) | all three toggled the same terminal (snacks identifies a terminal by cmd, cwd, env and count, not by position), so it stayed where it was first opened | `<leader>tf` / `th` / `tv` = one **shared** terminal (moves to the key's position; same key again hides it); `<leader>tF` / `tH` / `tV` = one terminal **per position** (`env = { KRAXLI_TERM = position }`). `<M-;>` (normal + terminal) toggles the right per-position one; it replaces `<C-'>` (the user's terminal sends neither `<C-'>` nor `<C-;>`). Same keys in AstroNvim (toggleterm, `lua/plugins/kraxli/toggleterm.lua`) |
| conform `:Format` (2026-12-23) | created in the conform spec's `init`, which replaced LazyVim's `init`, so conform was never registered with `LazyVim.format`: `<leader>cf` said "No formatter available" in markdown (only the LSP was known) | `:Format` is created when conform loads (`cmd = "Format"`); LazyVim's registration runs again |

## 5. Not carried over because they were inactive in the old config

These were in the reference repo but never ran: disabled (`enabled = false` / an `enabled` function
that is false here), in files that aren't loaded (`*.lua_`, `*.luaX`), or in the un-imported
`community.lua`. They are not ported, together with their keymaps, autocmds, commands and completion sources:

- **Disabled:** vim-slime + vim-slime-cells, neorg, vim-wakatime, neo-img,
  none-ls, mason-null-ls, LuaSnip, org-bullets.nvim, nvim-metals.
- **Not loaded:** avante (`avanteX.lua_`, including the blink `avante_*` sources and `Avante` filetype
  entries), codeium, copilot-chat, minuet, nvim-orgmode (`orgmode-nvimX.luaX`), astrocommunity
  `pack.markdown` + `vimtex` (`community.lua`).
- `norg` filetype entries in the text/prose autocmds are dropped together with neorg.

## 5b. LazyVim UI kept instead of AstroNvim (user decision)

- Command line: LazyVim blink cmdline completion; only the old cmdline keymaps kept. Position (user request,
  2026-11-30): `vim.g.kraxli_cmdline` in `lua/config/options.lua`, `"classic"` (default) = noice's
  `cmdline` view, a normal command line at the bottom like AstroNvim's, showing the typed `:` `/` `?` instead
  of noice icons; `"popup"` = LazyVim's centred popup. Messages/notifications stay with noice either way.
  `cmdheight = 0` like AstroNvim (LazyVim: 1): no reserved empty row under the statusline; the command line
  covers the statusline row only while typing (classic) or stays in the popup.
- Command-line `<Right>` (fix, user report; same in `~/.config/nvim-astro-cl`): inside the line it moves the
  cursor (closing the completion menu). Only at the end of the line does it complete (accept the ghost text,
  else open the menu / insert the next item). The old mapping never fell back to moving the cursor.
- Notifications: snacks notifier with LazyVim defaults (old: 1 s timeout, bottom-up).
- LSP signature help: LazyVim/noice default (old: blink signature window always on).

- **Icons back to AstroNvim's set** (user request, 2026-11-30): `lua/kraxli/icons.lua` is AstroNvim v6's
  astroui icon table, copied verbatim. Used for LazyVim's diagnostic signs/lualine diagnostics, lualine git
  diff and dap signs (`lua/plugins/icons.lua`), the fold chars in the fold column (`options.lua`), neo-tree
  folder/expander/modified/git-status symbols, trouble fold/folder icons, and blink's menu kind icons
  (AstroNvim's provider: mini.icons for LSP kinds, file/folder icons for paths, snippet icon for snippets).
  LazyVim's own kind table (lualine/aerial) is unchanged. The font is the terminal's (no `guifont` in
  either config).
- **Git changes** stay marked like in AstroNvim: gitsigns `signcolumn = false`, `numhl = true`, i.e. the
  line number of an uncommitted added/changed/deleted line is coloured (green/yellow/red), no sign bar.
  Unchanged since the migration; now covered by a test.
  Colour of **changed** lines (user request, 2026-11-30): strong yellow `#ffd700` on dark backgrounds,
  dark green `#1b5e20` on light ones, same weight as the other line numbers (was catppuccin's yellow `#eed49f`); also for staged changes and
  changed+deleted lines. Re-applied on `ColorScheme` and when `background` changes (`lua/plugins/gitsigns.lua`).
  Added/deleted lines keep the colorscheme's green/red.

- **One checkbox toggle** (user request, 2026-12-01; same change as in `nvim-astro-claude`):
  `utils.toggle_checkbox` replaces `handle_checkbox_line/_bullets/_range` and telekasten's `toggle_todo`
  (removed from `kraxli/notes.lua`). Bullets `-` `*` `+` and numbered items (`1.` `2)`):
  `x` → `- x` → `- [ ] x` → `- [x] x` → `x` (user request, 2026-12-09: the plain list item and "no list" are
  part of the cycle; a done item loses bullet and checkbox, indentation is kept; same in
  `~/.config/nvim-astro-cl`); partial states (`[.]` `[o]` `[O]` `[/]` `[>]` …) → `[x]`; markdown headings are
  left alone, blank lines too in visual/range toggles (a single empty line gets `- `); the cursor stays on
  the same text. Keys: `<leader>zt` (n, x = selected lines) and `<C-Space>` (n, x), the latter now
  buffer-local in list filetypes (it was obsidian's global key; elsewhere `<C-Space>` stays flash's
  treesitter selection); obsidian panel "toggle todo" uses it too. The checkbox picker
  (`select_checkbox`) offers bullets.vim's `[.]` `[o]` `[O]` states as well. bullets.vim also runs in
  `quarto` and `gitcommit`. Not ported from nvim-astro-claude: bullets' `<leader>x` toggle (here `<leader>x`
  is LazyVim's lists/trouble prefix) and the render-markdown checkbox icons (no render-markdown here).

- **`<Esc><Esc>` = normal mode in lazygit and sidekick terminals** (user request, 2026-12-01): a single
  `<Esc>` still goes to lazygit / the AI CLI; a second `<Esc>` within 200 ms switches to terminal normal
  mode (`kraxli.term.double_esc`, like snacks' `term_normal`; also `<M-Esc>`, which is what two very fast
  `<Esc>` can arrive as). Before, `<Esc>` there was only passed through (normal mode only via `jj` /
  `<C-n>` / `<C-\><C-n>`). Other terminals keep the global single-`<Esc>` → normal mode.

## 5c. Overlaps removed after the transition (user decision, 2026-11-29)

- **Python formatting: ruff only.** conform `python = { "ruff_organize_imports", "ruff_format" }`; the
  `formatting.black` extra and isort/black (old config) are gone. ruff also lints via its LSP.
- **Markdown LSP: marksman only.** `markdown_oxide` (old config) is disabled (`enabled = false`, so
  mason-lspconfig doesn't auto-enable the installed binary); `after/lsp/markdown_oxide.lua` removed.
- **Virtual environments: uv.nvim only.** venv-selector (LazyVim lang.python, old config) is disabled;
  `<leader>vv` now opens uv.nvim's venv picker (`<leader>ve` too); LazyVim's `<leader>cv` is gone.
- **basedpyright progress hidden.** A noice route skips basedpyright's LSP progress messages (they popped up
  constantly in the bottom-right corner while typing). Other servers' progress still shows.

- **Markdown preview: markdown-preview.nvim only.** render-markdown (lang.markdown / old config) is disabled;
  markmap and glow (old config) are not installed. Lost with render-markdown: in-buffer rendering and its
  checkbox/callout completions.
- **Commenting: LazyVim default.** The `coding.mini-comment` extra is removed; native `gc`/`gcc` +
  ts-comments (LazyVim default) do the commenting.
- **Project / cwd: one owner.** The `util.project` extra (unmaintained ahmedkhalf/project.nvim) is removed.
  The `kraxli_autochdir` autocmd is the only thing that changes cwd: real files only (no URLs such as
  `oil://`, no special buffers), never to `$HOME` or `/`, same markers as `vim.g.root_spec`. `<leader>fp` is
  LazyVim's snacks projects picker (frecency, tab-local cd + session restore) using the same markers.
  uv.nvim's `UVInit` / `UVAddDefaults` / `UVDeleteProject` now act on the current project root instead of the
  directory nvim was started in.

- **Git tools (user decision):** lazygit keeps all LazyVim keys (`<leader>gg` root, `<leader>gG` cwd) plus
  (`<leader>tl` removed 2026-12-25, user request); Neogit stays for status/commit on `<leader>gN` / `<S-Tab>` / `<leader>gn`; codediff, gitsigns
  and the snacks gh pickers (`<leader>gi/gI/gp/gP`) stay. The `util.gh` extra (gh.nvim + litee,
  `<leader>G…`) is removed: not in the old config and duplicates the snacks gh pickers.

- **Quickfix: quicker.nvim only.** nvim-bqf (old config) is removed. Its preview and fuzzy filter are covered by
  the snacks quickfix picker (`<leader>sq`); its `-` / `|` split keys are kept as qf-buffer maps
  (`quickfix.lua`). bqf's sign marking / `zf` fzf filter are gone.
- **Notes: telekasten → obsidian.nvim** (so telescope.nvim is no longer installed). Configured to match the old
  telekasten setup: home `vim.g.dirPkd`, `daily/` (YYYY-MM-DD), `weekly/` (YYYY-Www), `templates/`
  (`telekasten_base.md` for new notes, `{{title}}`/`{{date}}`/`{{uuid}}`), `img/` (`pasted_img_<timestamp>`,
  `![](relative/path)`), `uuid-title` file names (`%Y%m%d-title`), plain `[[path]]` links incl. subdirs, no
  frontmatter, no UI rendering, no buffer keymaps, notes created next to the current note. All `<leader>z…`
  keys, `<c-space>`, insert `]]`, `:Tk` and the calendar keep their old meaning (`lua/kraxli/notes.lua` covers
  weekly notes, telekasten's toggle_todo, yank link, find friends, image link/browse/preview, calendar
  hooks and the panel). Differences:
  - `:Tk` opens the `:Obsidian` command menu instead of the telekasten panel (`<leader>zz` is the panel).
  - Daily notes contain one blank line instead of being 0-byte files.
  - Following a missing `[[link]]` asks before creating the note (obsidian.nvim behaviour).
  - Insert `]]` (markdown buffers) opens obsidian's note picker; typing `[[` also completes links.
  - `<leader>zfd` / `<leader>zfw` use obsidian's note picker on `daily/` / `weekly/`.
  - In note buffers obsidian.nvim's in-process LSP attaches next to marksman (both offer `[[` completion).
  - obsidian.nvim only loads when the notes home exists (telekasten silently fell back to ".").

- **org.nvim: default keymaps** (user decision, 2026-11-29). The old overrides are dropped: next/prev TODO
  `<leader>ot`/`<leader>oT` → `cit`/`ciT` (and `<S-Right>`/`<S-Left>`), set tags `<leader>o:` → `<leader>ot`,
  open at point `<leader>oO` → `<CR>` / `gx`. Exception: `open_at_point` leaves out org's default
  `<leader>oo`, so the global `<leader>oo` (open gtd-actions) also works in org files. This also removes a
  timeout clash: the old `<leader>oT` was a strict prefix of org's `<leader>oT…` table keys.

## 5d. Legacy AstroNvim (Micah's astrocore) leftovers removed (user decision, 2026-11-29)

- **Redundant with LazyVim, deleted (no behaviour change):** `mapleader`, `maplocalleader`, `splitkeep`,
  diagnostics `severity_sort` / `update_in_insert` / `virtual_lines = false`, `codelens = false`, LSP `K` / `gD` keys.
- **Filetypes dropped:** ansible, packer (`.pkr.hcl`), CloudFormation yaml detection, `/tmp/neomutt*`, `.mdx`,
  `.j2`/`.jinja2`, `.nf`/`.nf.test` (+ the vim-language-nextflow plugin and the nextflow/packer icons),
  `*/kitty/*.conf` → bash and `.env.*` → sh (Neovim's own `kitty` / `env` filetypes apply now). Kept:
  `docker-compose.y(a)ml` → `yaml.docker-compose` and `qmd`/`rmd`/`Rmd` → quarto.
- **Dropped:** the insert-mode inlay-hint toggle (astrolsp) and terminal `<C-BS>` (duplicate of `<Esc>`/`jj`/`<C-n>`).
- **`<leader>qq`** (LazyVim "Quit All") is back; `<leader>Q` (quit with save popup) stays.
- **Internal:** the AstroNvim helper layer is reduced to what oil.lua uses; the `q`-closes-buffer autocmd moved
  to `snacks.lua` (it calls `Snacks.bufdelete`). No behaviour change.

## 5e. Simplifications without behaviour change + small requests (2026-11-29)

- Removed duplicates of LazyVim/extras: Mason entries installed by extras or by configured LSP servers
  (sqlfluff, ruff, prettier, shfmt, stylua, markdownlint-cli2, markdown-toc, marksman, texlab, taplo,
  r-languageserver, typos-lsp), treesitter parsers provided by LazyVim/extras (kept: csv, julia, css), the
  quarto.lua parser list, conform `lua`/`sh`, `marksman = {}`, `vim.g.lazyvim_picker`, `vim.g.root_lsp_ignore`.
  Verified against the merged opts at runtime.
- Removed dead code: `has_words_before` (blink.lua), `set_csv_app` (r.lua), `term.get()`, the never-matching
  `lspinfo`/`nofile`/`term` patterns of the special-close autocmd, and the unused **lua-json5** plugin (old
  config; nothing required it).
- `lua/kraxli/astro.lua` deleted (helpers inlined into oil.lua; oil checked: hidden files, `gd`, keys, refresh).
- `CLAUDE.md` rewritten as a concise current-state guide (the migration plan lives on in this file's history).
- **Thinner, instant indent-scope line:** mini.indentscope `symbol = "▏"` (LazyVim uses `"│"`) and
  `draw = { delay = 0, animation = none }` (default: 100 ms delay + growing animation) — user requests.
  No indent-scope line in `org` and `markdown` buffers (`vim.b.miniindentscope_disable`) — user request.
- **`<leader>fw` / `<leader>fW` "Find words"** (AstroNvim key, user request): `fw` = `<leader>sg` (grep in
  the root dir), `fW` = `<leader>sG` (grep in cwd). Old AstroNvim `fw` grepped in cwd. LazyVim's `<leader>/`,
  `<leader>sg`, `<leader>sG` stay.

- **which-key popup cursor** (user request): the popup gets a highlighted entry. `<Down>`/`<C-j>` and
  `<Up>`/`<C-k>` move it (wrapping; the popup scrolls one line ahead of the selection, so it never disappears under the footer), `<CR>` / `<Right>` / `<C-l>` run the
  highlighted entry exactly as if its key were pressed (a group opens its popup), `<Left>`/`<C-h>` go back a
  level. which-key's own keys (`<C-d>`/`<C-u>`, `<BS>`, pressing an entry's key) still work. A real mapping
  on one of these keys wins, except that `<CR>` runs the selection once one exists (`<leader><CR>` is your
  template jump). If the popup is laid out in several columns the arrows fall back to scrolling.
  In visual / select mode the plain arrows are not intercepted (the popup opens right after `v`, and
  `<Left>` = "back" swallowed the key, so the cursor could not move left); use `<C-j>`/`<C-k>`/`<C-l>`/`<C-h>`
  there (fix, user report; = `~/.config/nvim-astro-cl`).
  Implemented in `lua/kraxli/whichkey.lua` (wraps which-key's key dispatcher and redraw).
- **which-key group labels fixed** (one label per group, no duplicates; user request 2026-12-22):
  `<leader>o` "+Org" (`org.lua`; the overseer extra's "overseer" label is filtered out in `overseer.lua`),
  `<leader>m` "+ Overseer" (`overseer.lua`), `<leader>q` = LazyVim's "quit/session" (in quarto buffers the
  buffer-local "Quarto / quit": quarto keys plus LazyVim's quit/session keys; buffer-local labels of quarto
  and iron are added once per buffer, FileType fires several times), `<leader>R` "refactor / rest". `<leader>uf`/`uF` (buffer/global
  autoformat) are created once on the swapped keys (`options.lua` wraps `LazyVim.format.snacks_toggle`), so
  the keymap and the which-key label agree (old: re-mapped in keymaps.lua, which left LazyVim's labels too).
  `<leader>R` is shared by refactoring.nvim and the util.rest extra (kulala): kulala's keys are mostly
  `.http`-buffer-local (global ones: `<leader>Rb` scratchpad, `<leader>Rr` replay) and take precedence in
  `.http` files; `lua/plugins/rest.lua` drops kulala's duplicate group stub.

- **Command-line abbreviations** (`W`→`w`, `ww`→`w!`, `X`→`x`, `qq`→`q!`, `ee`→`e!`, …) now expand only when
  they are the whole `:` command line typed so far (old: anywhere, e.g. `:lua W.x` became `:lua w.x`) —
  user request.

- **Faster lazy-loading** (user request, measured): markdown-preview loads only on its commands/keys
  (old: on markdown/html/text/quarto, ~340 ms on the first such file); obsidian.nvim only for `.md` files
  inside the vault (old: every markdown file); vim-abolish on the first insert in its filetypes (old: on
  opening them); org.nvim on `.org` files, `:Org` and its global keys (old: VeryLazy); quicker.nvim on the
  `qf` filetype and `<leader>xq`/`xl` (old: VeryLazy). Behaviour is unchanged once loaded.

- **Faster markdown buffers** (user request, measured in a real terminal; same fixes in the AstroNvim
  config `~/.config/nvim-astro-cl`). Opening a big note in the vault took 2.0–2.5 s, now ~1.2 s:
  - `queries/markdown_inline/matchup.scm` replaces vim-matchup's query with an equivalent one (open and
    close delimiters as separate anchored patterns). The plugin's version took ~430 ms to compile on
    the first markdown buffer of every session, this one ~5 ms; `%` / match highlighting unchanged.
  - obsidian.nvim: its per-note "is blink configured for LSP completion?" check is disabled (it can never
    warn with our blink sources), so blink.cmp + sources load on InsertEnter again instead of on the
    first note (~85 ms).
  - rainbow-delimiters is off in `markdown` buffers (its markdown query is empty; it only coloured
    brackets inside fenced code blocks, but parsed every injected block on open). Quarto keeps it.
  - Left as is: German spell dictionary (~120 ms, first text buffer), nvim-treesitter's latex highlight
    query (~500 ms, once per session, only for notes with `$math$`).

- **Completion: nothing preselected** (user request; = old AstroNvim default): blink
  `completion.list.selection = { preselect = false, auto_insert = true }`. `<CR>` inserts a newline unless an
  item was picked with `<Down>`/`<C-j>`/`<Tab>` (LazyVim preselects the first item, so `<CR>` accepted it).

- **Key timing** (user request): `timeoutlen` = LazyVim's 300 ms (old AstroNvim 500) — wait after keys
  that start a longer mapping (`jj`/`jk`, `]]`, `q`, `>`, `,` …); which-key popup `delay` 300 ms (default
  200; plugin popups 0; an earlier 50 ms made the popup flash on fast mappings like `<leader>e`). Same
  values in the AstroNvim config `~/.config/nvim-astro-cl`.

- **`q:` no longer mapped** (user request; old: `q:` → `:`): it made `q` (close buffer) wait for
  `timeoutlen`. `q` now acts instantly; command history via `<leader>:` (snacks picker), the
  command-line window stays on `c:`. The mapping is kept commented out in keymaps.lua.

- **Copy / paste in the command-line window** (`q:` / `c:`; user request): `<C-c>` copies the command under
  the cursor (normal) or the selection (visual); `<C-v>` pastes (normal / visual / insert). Replaces the
  built-in `<C-c>` ("continue on the command line") and `<C-v>` (visual block / literal insert, use `<C-q>`)
  in that window only.

- **`<C-c>` copies in snacks pickers** (user request): copies the selected entry (e.g. a command in
  `<leader>:`) to the clipboard and keeps the picker open; snacks default: `<C-c>` closes it (`<Esc>` still does).
  In the picker's normal mode `yy` does the same (default: yanks the search text). Both copy all marked entries
  (`<Tab>`, `<C-a>`) one per line if any (snacks' yank: only the current one). `v`/`V` in the search field's
  normal mode jump into the list and start a selection there; `y`/`<C-c>` copy the selected range.
- **`<C-c>` on the command line** (`:` and searches; user request) copies the text typed so far and keeps
  editing (default: abort; `<Esc>` still aborts).

- **`<leader>fc` = commands, `<leader>fC` = config files, `<leader>fk` = keymaps** (user request; LazyVim:
  `fc` = config files; commands / keymaps stay on `<leader>sC` / `<leader>sk` too).

- **org.nvim `<leader>oC` toggles the column view** (user request; org.nvim's `column_view` key only opens /
  redraws it, `q` closes): closes an open overlay or table column view, else opens one.

- **org.nvim closing timestamp** (user request, 2026-12-15; same in `~/.config/nvim-astro-cl`): `log_done = "time"`
  adds `CLOSED: [date time]` when an entry becomes DONE (removed again when it goes back to TODO). This is
  nvim-orgmode's `org_log_done = "time"` under org.nvim's name. The requested keywords `TODO | DONE` are
  org.nvim's default `todo_keywords`, so they are not set.

- **org.nvim `<leader>ob` = next TODO state, babel on `<leader>oB…`** (user request, 2026-12-15; same in
  `~/.config/nvim-astro-cl`, where `<leader>ot` stays as well): all of org.nvim's babel keys move from
  `<leader>ob…` to `<leader>oB…` (`oBe` execute, `oBt` tangle, …; taken from org.nvim's defaults, so new
  babel keys move along), and `<leader>ob` cycles TODO → DONE → none like `cit`. org.nvim's hardcoded
  which-key group "babel" on `<leader>ob` is moved to `<leader>oB` (wrapped `org.mappings.register_which_key`).

- **org.nvim new headings: `SCHEDULED:` + `CREATED:` lines, indented** (user request, 2026-12-15/16; same
  in `~/.config/nvim-astro-cl`): `new_entry = { created = true, scheduled = true, properties = false }` at the
  top of the org spec file, for every heading org.nvim inserts (`M-RET`, `<C-CR>`, `<C-S-CR>`, subheadings, …;
  its `User OrgInsertHeading` event = Emacs `org-insert-heading-hook`) and for the capture template `t`.
  `scheduled` adds `SCHEDULED: <today>`, `created` adds `CREATED: [now]`: with `properties = false` (default)
  as a standalone line below the planning line (org reads it as text), with `true` as a property in a
  `:PROPERTIES:` … `:END:` drawer.
  `adapt_indentation = true` (org-adapt-indentation t): planning lines, drawers and body are indented under
  the heading text (`** x` → 3 spaces); the capture template carries the level-1 indent (2 spaces) itself
  (capture keeps template lines as written). Capture template `t` = `* TODO %?` + those lines (AstroNvim:
  `SCHEDULED: %t` only). Always: org.nvim puts a heading inserted at the end of a headline directly below it,
  i.e. above that headline's planning / `CREATED:` line / drawer; the hook moves that metadata back above, so
  a new heading always starts after the previous entry's metadata (body text after it then belongs to the new
  heading, as in Emacs; `<C-CR>` inserts after the whole subtree). Headings typed by hand are not touched.

- **Done list items italic and faded** (user request, 2026-12-16; same in `~/.config/nvim-astro-cl`, set up in
  its `init.lua`): in markdown, text and org buffers the text after a checked box (`- [x] …`, `1. [X] …`, nested
  too) is drawn with `KraxliDoneItem` = italic, fg 60 % Normal fg / 40 % Normal bg (light background: 75 %, a
  bit darker; recomputed on `ColorScheme` / `background` change). `lua/kraxli/done_items.lua`, a plugin-free decoration provider (visible lines only, priority
  250 over treesitter / org.nvim); the checkbox keeps its colour, bold / links keep their other attributes.
  Settings in the module: `filetypes`, `fg_share`, `fg_share_light`.

- **Quarto outline: headers in markdown, code symbols in code cells** (user request, 2026-12-19; same in
  `~/.config/nvim-astro-cl` on aerial): `<leader>cs` (and until 2026-12-23 `<leader>lS`) toggles
  outline.nvim through `lua/plugins/outline.lua`. In quarto buffers the only symbol provider is otter-ls, which
  answers for the language at the cursor (nothing in markdown), so the outline showed headers or code at
  random. Now the key press checks the language at the cursor (otter): markdown → outline.nvim's markdown
  provider (quarto added to `providers.markdown.filetypes`; the LSP provider declines the buffer via
  `vim.b.kraxli_outline_md`), code cell → LSP, always otter-ls (→ the cell's server; outline.nvim would take the first client with symbols,
  which on quarto buffers can be `r_language_server`, which never answers there). An open outline switches when the
  language changed, else the key closes it. Quarto filter = LazyVim's default kinds + `Variable`, `Constant`,
  `String` (= the headers). Only on the key press: nothing runs at file open.

- **sidekick scrollback: 20000 lines** (user request, 2026-12-20; same in `~/.config/nvim-astro-cl`): the CLIs
  run in tmux (`cli.mux.enabled`); `<Esc><Esc>` / the mouse wheel open a scrollback buffer with the last
  `cli.mux.dump` lines of the tmux pane, now 20000 instead of 2000. tmux keeps only its `history-limit`
  (default 2000, no `~/.tmux.conf`), so for more than 2000 lines tmux's limit has to be raised as well.

- **sidekick NES on** (user request, 2026-12-20; same in `~/.config/nvim-astro-cl`; AstroNvim had
  `nes.enabled = false` and the Copilot LSP blocked via astrolsp `handlers = { copilot = false }`):
  `nes.enabled = true`: NES uses the Copilot LSP (`copilot-language-server`). In LazyVim that is copilot.lua's
  own client (the `ai.copilot` extra disables lspconfig's `copilot`), in AstroNvim a second Copilot server
  next to copilot.lua. copilot.lua keeps the ghost text (its own `nes` stays off). sidekick loads on file open (`LazyFile` / `User AstroFile`)
  instead of only on its keys, so NES sees edits from the start. `<leader>ae` = **Apply NES** (applies the
  suggestion wherever it is); `<Tab>` does NES only with `vim.g.kraxli_tab_nes = true` (default `false`, user request); `<leader>uN` toggles NES (LazyVim).

- **Insert inlay hints** (user request, 2026-12-20; same in `~/.config/nvim-astro-cl`, new in both):
  `<leader>ch` (was `<leader>lt` until 2026-12-23) inserts the inlay hints of the current line, `<leader>cH` (was `lT`) those of the whole buffer (e.g.
  basedpyright's `-> float`, `x: float`, `width=`), using the text edits the server sends with each hint
  (`lua/kraxli/inlay_hints.lua`; asks the server afresh, so it also works while hints are hidden with `<leader>uh`).
  Only in buffers whose LSP has inlay hints.

- **AstroNvim keys added back** (user request, 2026-12-23; only where the key was free in LazyVim):
  visual `<C-Up/Down/Left/Right>` block selection, terminal `<C-BS>` = terminal normal mode, `<leader>zx`
  paste image (= `<leader>P`), `<leader>h` dashboard, `[r` / `]r` previous / next reference (= LazyVim's
  `[[` / `]]`), insert `<C-s>` signature help (= `<C-k>`; normal `<C-s>` stays unmapped), visual `<Tab>` /
  `<S-Tab>` indent / unindent keeping the selection (visual only; snippet jumps in select mode keep `<Tab>`),
  `<leader>bO` sort buffers (picks extension / directory / relative directory / buffer number / tabs; AstroNvim
  had `<leader>bs…`). Not added because taken: `<leader>w` (LazyVim's window group); `<F7>` was taken by Debugger stop and
  became the terminal key on 2026-12-25 (see below).

- **Alias keys removed, `<F7>` terminal, visual `<C-c>`** (user request, 2026-12-25; same in AstroNvim):
  REPL / R aliases `<leader>rT` (= `rR`), `<leader>ru` / `rxc` / `rxu` (= `rC`), `<leader>roh` / `rot` (= `rh` /
  `rt`), buffer list `<leader>b.` (= `bf`), lazygit `<leader>tl` (= `gg`) are gone. `<F7>` = `<C-/>` (terminal at
  the root dir; hides it in terminal mode); Debugger stop only on `<S-F5>`. org.nvim's Emacs keys `<C-c>c` /
  `<C-c>l` are dropped in visual mode after its setup, so visual `<C-c>` (yank) no longer waits `timeoutlen`
  (`<leader>oc` / `<leader>ols` still work on a selection). `]]` / `[[` already jump to references in Python
  (LazyVim's buffer-local LSP keys win over the ftplugin).

- **org: stuck projects and weekly review** (user request, 2026-12-27; same in AstroNvim, `lua/plugins/org.lua`
  `agenda`): `stuck_projects = { match = "+project/-DONE-CANCELLED", todo_keywords = { "TODO", "NEXT", "WAITING" } }`
  (org.nvim's default treats every level-2 heading as a project); `<leader>oa` `w` = custom command
  "Weekly review": week agenda + `WAITING` list ("Waiting for") + stuck projects.

- **org: same TODO / tag / link / table keys in both configs** (user request, 2026-12-27; same in AstroNvim):
  AstroNvim's `<leader>ot` / `<leader>oT` (next / previous TODO state) and `<leader>oO` (open link) are added
  next to org.nvim's `cit` / `ciT` / `<CR>` / `gx` (which AstroNvim now has too); set tags moves from
  `<leader>ot` to `<leader>o:`. org's table keys `<leader>oT…` move to `<leader>o|…` and `<leader>o7…` (`|` =
  AltGr+7), so `<leader>oT` no longer waits for a table key; the which-key "table" group is shown on both.

- **org: project states, `*.org` agenda files, refile everywhere** (user request, 2026-12-26; same in
  AstroNvim, `lua/plugins/org.lua` opts): `todo_keywords = { "TODO(t) | DONE(d)", "NEXT(n) WAITING(w) | CANCELLED(c)" }`
  (was org.nvim's `TODO | DONE`; no forced notes); two sets so that the next-state keys (`cit`, `<S-Right>`)
  go TODO → DONE first, then NEXT → WAITING → CANCELLED → none. Agenda files are `<vault>/**/*.org` (Windows
  `<vault>/org/**/*.org`; was every file), so archives (`*.org_archive`) are out of the agenda, TODO lists and
  tag searches; `agenda.text_search_extra_files = { "agenda-archives" }` keeps them in the text search.
  `refile = { max_level = 3, use_outline_path = "file", outline_path_complete_in_steps = false,
  allow_creating_parent_nodes = "confirm" }`: `<leader>or` offers the headings up to level 3 of all agenda
  files and the current file (was: level-1 headings of the current file). Guide: `ORG_GUIDE.md`.

- **Neovim 0.13 / plugin updates from the AstroNvim v7 merge** (user request, 2026-12-27; Micah's commits in
  `~/.config/nvim-astro-cl`): `after/lsp/taplo.lua` puts the schema catalog under `settings` (it was ignored, so
  TOML files had no schema validation); catppuccin overrides use the current treesitter groups
  (`@variable.parameter`, `@module`, `@markup.link.url` instead of `@parameter`, `@namespace`, `@text.uri`, which
  no longer exist); smart-splits from its new repository `smart-splits-nvim/smart-splits.nvim`; kitty-scrollback
  also loads on `:KittyScrollbackGenerateCommandLineEditing`; `buf =` instead of the deprecated `buffer =` in
  `vim.keymap.set` / `vim.keymap.del` options; `vim.uv` instead of `vim.loop` in the lazy.nvim bootstrap.

- **org: no error when an org buffer is wiped out** (bug fix, 2026-12-25; same in AstroNvim,
  `lua/plugins/org.lua` init): deleting an open `.org` file in neo-tree (or `:bwipeout`) raised "Conceal provider
  is not enabled" from org.nvim's BufWipeout handler, because the buffer's conceal provider was already off.
  `vim.api.nvim__buf_set_conceal_provider` is wrapped (before org.nvim loads) so that switching an already-off
  provider off is ignored; every other error still shows.

- **org pickers on `<leader>o…`** (user request, 2026-12-25; same in AstroNvim; org.nvim maps none of its
  pickers by default; snacks picker, jumps to the choice): `<leader>of` headlines of all agenda files
  (`pick_headline_all`), `oF` headlines of this file (org buffers), `od` today's agenda, `oN` open TODOs,
  `oG` a tag, then its headlines. org.nvim's deadline key moves from `<leader>od` to `<leader>oD`.

- **org: done tasks faded** (user request, 2026-12-25; same in AstroNvim, `lua/kraxli/done_items.lua`): a task
  with a done keyword (`* DONE …`, also `CANCELLED` etc. from `todo_keywords` / `#+TODO:`) gets
  `KraxliDoneHeadline` (the faded colour of done list items, italic, `nocombine`) on the headline text after
  the keyword (title, priority cookie, tags, links) and on its body up to the next headline. Keywords keep
  their colours: the TODO keyword, planning keywords (`CLOSED:`, `SCHEDULED:`, `DEADLINE:`, `CREATED:`), drawer /
  property names, list bullets and checkboxes. Sub-headlines have their own state. org.nvim's own
  `fontify_done_headline` only set the `Comment` colour on the title.

- **org lists always current** (user request, 2026-12-25; same in AstroNvim, `lua/plugins/org.lua`): before
  org.nvim collects its files (agenda views, TODO / tag / property searches, pickers), unmodified org buffers
  whose file changed on disk are reloaded (`:checktime` per org buffer, at most every 500 ms; Neovim otherwise
  only checks on focus changes, so a change from the other Neovim or a sync tool was missed while the file was
  open). An open agenda view refreshes itself when entered again after an org buffer changed (sum of the org
  buffers' changedticks). Files that are not open and change on disk while the agenda is open still need `r`.

- **`<C-§>` toggles comments** (user request, 2026-12-25; like VS Code's Ctrl+/ on a Swiss German keyboard; same
  in AstroNvim): normal = line (`gcc`), visual = lines, the selection stays (`gcgv`), insert = current line
  (`<C-o>gcc`). Only works if the terminal sends Ctrl+§ as its own key (CSI u / kitty keyboard protocol).

- **Yank history** (user request, 2026-12-22; same in `~/.config/nvim-astro-cl`, new in both): yanky.nvim
  only as history (`lua/plugins/yanky.lua`): the last 100 yanks, kept across restarts (shada), also text
  copied outside Neovim; `<leader>fy` opens them in the snacks picker. Unlike LazyVim's `coding.yanky` extra,
  `y`/`p`/`P`/`[y`/`]y` stay Neovim's keys and `<leader>p` stays the packages group. `<leader>fu` (a second
  "Resume last" next to `<leader>fx`) is removed; in AstroNvim `<Leader>fu` is AstroNvim's undo history again.

- **<CR> in lists like MS Word** (user request, 2026-12-22; same in `~/.config/nvim-astro-cl`): <CR> at the
  end of an item still starts a new item; on an **empty** item (also `- [ ] `) it moves the item one level
  back, and on level 1 it removes the bullet (old: removed the bullet at any level). Markdown/quarto/text/tex/
  gitcommit: bullets.vim `bullets_delete_last_bullet_if_empty = 2` (one level = one `shiftwidth`, bullet
  type follows `bullets_outline_levels`). Org: the `kraxli_org_lists` <CR> handler outdents to the indent of
  the parent item (else one `shiftwidth`); `o` in normal mode still clears an empty item.

- **Files hidden from all AI clients** (user request, 2026-12-21; same in `~/.config/nvim-astro-cl`, new in
  both): `vim.g.kraxli_ai_ignore` in `lua/user/settings.lua` (personal; now `{ "ids.txt", "cr_ids/" }`) lists
  files/directories (`name` anywhere, `dir/` directory anywhere, `/abs` or `~/p` path, globs allowed).
  `lua/kraxli/ai_guard.lua` enforces it: copilot.lua `should_attach` (ghost text and, in LazyVim, NES),
  `root_dir` of the vim.lsp `copilot` config (AstroNvim NES, `<leader>al`), sidekick context (`{file}`,
  `{this}`, `{selection}`, … fail in such a buffer; `{buffers}` leaves them out), and Claude Code started by
  sidekick gets `Read(…)`/`Edit(…)` deny rules via `--settings`. Not covered: other CLI agents (Copilot CLI,
  Gemini, agy) and shell commands an agent runs; a notification says when something was held back.
  The list also holds the notes vault `~/Gdrive/PKD/` (user request, 2026-12-22). Copilot (copilot.lua)
  no longer completes in markdown: LazyVim's `ai.copilot` extra enables it, now `filetypes = { markdown =
  false }` (= copilot.lua's default and AstroNvim; user request, 2026-12-22).
  **One chosen model may see these files** (user request, 2026-12-24):
  `vim.g.kraxli_ai_ignore_model = "provider/model"` in `lua/user/settings.lua`, e.g. `"ollama/qwen2.5-coder:7b"`
  (local) or `"ollama/qwen3-coder:480b-cloud"` (Ollama cloud: the files go to ollama.com); `""` (default) = no
  model. Only codecompanion used it; the option stays for other plugins, which have to ask
  `require("kraxli.ai_guard").model_allowed(provider, model)`. No current plugin does: Copilot, sidekick and
  Claude Code stay blocked.

- **codecompanion.nvim removed** (user request, 2026-12-24; also in `~/.config/nvim-astro-cl`): added on
  2026-12-20, not used. `<leader>C…` and `<C-,>` are free again; AI = sidekick (`<leader>a…`, `<C-.>`) and
  copilot.lua + blink.

- **Web-link snippet in markdown / org** (user request; new): typing `))` at the start of a word inserts
  `[text](url)` / `[[url][text]]` as a snippet (text first, then URL); visual `<leader>zL` turns the
  selection into a link. A URL in the clipboard is filled in. No insert mapping (an `InsertCharPre`
  autocmd), so `)` never waits and `(foo (bar))` is unaffected. Code: lua/kraxli/links.lua + mini.lua.
  File-based companion: `snippets/markdown.json` / `snippets/org.json` (VS Code format, loaded by
  mini.snippets `from_lang`) with a `link` snippet in the completion menu (URL = clipboard, unchecked).

- **Own snippets ported** (user request): `snippets/markdown.json` (65 + the `link` snippet), `quarto.json`
  (60), `r.json` (`R-imports`), `vue.json` (`setup`), copied unchanged from the AstroNvim repo's branch
  `v6k` (they are no longer on its `main`). Fenced code blocks (`codeblock-python`, `-R`, `-lua`, `-sh`,
  `-matlab`, `-mermaid`), quarto chunks (`qpython`, `qR`, `qlua`, `qjulia`, `qmermaid`), reveal.js slide
  helpers, cross-refs etc. Quarto buffers resolve to the markdown parser, so they get `markdown.json`.
  The old `package.json` (VS Code language map) is not needed: mini.snippets loads `snippets/<lang>.json`.

## 6. Code organisation (no behaviour change)

- **Vimscript functions translated to Lua** (user request, 2026-11-30): `Header_promote`, `Header_demote`,
  `NumberedList` (old raw.lua, were verbatim in `kraxli/vimfuncs.lua`) → `kraxli/markdown.lua`
  `header_promote` / `header_demote` / `numbered_list`; `:Number` is a Lua command on the same function.
  Same results as the Vimscript (compared on 180 header cases × counts and the list cases), including
  the old quirk that leading whitespace counts as a header level. The global Vimscript names are gone
  (`:call Header_promote()` no longer works; use `:HeaderPromote` / `<leader>zh`). calendar-vim's
  `KraxliCalendarAction`/`KraxliCalendarSign` wrappers were dropped: `g:calendar_action`/`g:calendar_sign`
  are `v:lua.require'kraxli.notes'.calendar_action`/`…calendar_sign`.

- Plugin-specific keymaps, autocmds and user commands live in the plugin's own file in `lua/plugins/`.
  Global files hold only plugin-free mappings and commands. In the old config, many plugin maps were
  spread across `astrocoreX.lua`, `mappingsX.lua`, `autocmdsX.lua` and `snacksX.lua`.

## 7. Other behaviour changes

- **overseer v2** (installed version): `OverseerQuickAction` and `OverseerInfo` no longer exist, so
  `<leader>ma` → `:OverseerTaskAction` and `<leader>mi` → `:checkhealth overseer`. The task-list
  detail keys (`K`/`J` IncreaseDetail/DecreaseDetail) have no v2 equivalent and were dropped.
  `<C-p>`/`<C-n>` scroll the output.
- **venv-selector** (installed version): the old `name`, `parents`, `picker`, `anaconda_base_path`
  and `anaconda_envs_path` options no longer exist; only `notify_user_on_venv_activation = false` is set.
- **R.nvim**: the old `graphical_device` local was never passed to R.nvim, so it isn't ported.
  `view_df.open_app` now opens visidata in a Snacks terminal instead of toggleterm.
- **`zb` / `sb` / `zi`** use register `z` (`"zciw**<C-r>z**`) instead of vim-sandwich's `sa*`.
- **German spell file**: `spelllang=de_ch,en` (Swiss German, user request; old: `de,en`) needs `de.utf-8.spl`
  (its `de_ch` region: `ss` instead of `ß`); it was copied from the AstroNvim data
  dir (`~/.local/share/nvim.astro/site/spell/`) to `~/.local/share/nvim/site/spell/`, so Neovim does
  not prompt to download it.
- **smart-splits v2**: `at_edge` moved to `move.at_edge`. The kitty integration is now the separate
  `smart-splits-nvim/backend-kitty` plugin (build `./kitten/install_relative_resize.lua` replaces the old
  `./kitty/install-kittens.bash`), selected with `mux.backend` and `warn_if_unusable = false`. It only
  activates in a kitty with `allow_remote_control` + `listen_on`; there is no `~/.config/kitty/kitty.conf`
  yet, so kitty⇄nvim pane navigation was not active in the old setup either.

- `maplocalleader` is `,` (user request; = the old AstroNvim config; LazyVim default `\`). Set in
  `lua/config/options.lua`, so LazyVim extras (vimtex `,ll` …), R.nvim and table-mode (`,tm`) use it.
  Side effect: `,` (repeat `f`/`t` backwards) waits `timeoutlen` because `,…` mappings exist.
- `i_`, `a_`, `i-`, `a-` … pair text objects come from **mini.ai** instead of the old `f…F…` normal-mode
  maps. mini.ai can also search across lines (n_lines), so results differ in edge cases.
- `ak` (treesitter `@block.outer`) moves to mini.ai custom textobjects. If that is not set up,
  mini.ai's `o` (block/conditional/loop) is the closest substitute.
- Colorscheme is fixed to `catppuccin-macchiato`. The old last-used-colorscheme cache was dead code,
  because init.lua always forced macchiato.
- Overseer: old templates and commands are kept. If the installed overseer version uses a different
  API (`run_task` vs `run_template`), the calls are adapted with the same behaviour.
- AstroNvim *defaults* not listed here are generally not re-created. The user's own customisations
  and the AstroNvim keys they depended on are. Examples of what is not re-created: `<leader>h` home,
  `<leader>/` comment (use `gcc`), `<leader>p*` package keys other than `pl`/`pu`/`pS`/`pm`,
  `<leader>tn`/`tu`/`tt` (node/gdu/btm terminals).
- **`magic = false` is dropped.** Neovim's default (`magic` on) is used, as `:help 'magic'` recommends:
  the option exists only for Vi compatibility, and scripts and plugins assume it is on. Effects:
  - In `/`, `?`, `:s`, `:g`, `:vimgrep` patterns, `.`, `*`, `[…]` and `~` are special **without** a
    backslash. `/a.b` now matches `axb`; for a literal dot, write `/a\.b`.
  - Under nomagic these needed a backslash (`\.`, `\*`, `\[`). Typed that way they now mean literal
    characters (`\.` = a dot), so old nomagic habits produce the opposite result.
  - `^` and `$` behave as before (special in both modes).
  - In `:s` replacements, `&` is the whole match and `~` is the previous replacement. For a literal
    `&`/`~`, write `\&`/`\~` (nomagic was the other way round).
  - The old literal-by-default rules for a single pattern: start it with `\M` (nomagic: only `^`, `$`
    and `\` are special, everything else is literal unless escaped), e.g. `/\Ma.b*c`.
  - Plugin regexes (vim.regex, `vim.fn.search`, `matchstr`, … in grug-far, telekasten, bullets,
    flash, …) now run with the semantics they were written for.
  - **Literal search by default** (user request, 2026-12-28; same in AstroNvim): `/` and `?` in normal
    mode type `/\M` / `?\M`, and `/` after `:s`, `:%s`, `:'<,'>s` (also with line numbers) adds `\M` to the
    pattern (= the old `magic = false` rules). So `/a.b*` and `:%s/a.b/X/` match only that text; `\.` = any
    character, `\*` = repeat, `\[…\]` = set. Delete the `\M` for a regex search.
    Not affected: `:g/`, `:vimgrep`, `*` / `#`, operator searches (`d/…`), `:s` with another delimiter (`:s#…#`).
