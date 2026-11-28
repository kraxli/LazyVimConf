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
- **LazyVim override**: a LazyVim default removed or changed in favour of the old behaviour.

## 1. Keymap conflicts resolved

| Key | AstroNvim (old) | LazyVim default | New behaviour | Type |
|---|---|---|---|---|
| `<leader>c` | close buffer (AstroNvim default) | code group | **code group** (LazyVim); close buffer = `q`, `<leader>bd`, `<C-D>` (insert) | Dropped |
| `<leader>C` | force close buffer | — | not mapped; use `<leader>bD` (LazyVim "delete buffer and window") or `:bd!` | Dropped |
| `<leader>w` | save (AstroNvim default) | windows group | **windows group** (LazyVim); save with `:w` / `W` / `ww` abbreviations | Dropped |
| `<leader>l` | LSP group | `:Lazy` | **LSP group** (old); Lazy on `<leader>pl` | LazyVim override + Moved |
| `<leader>q` | disabled; quarto prefix | quit / session group | **quarto prefix** (buffer-local); `<leader>qq` removed | LazyVim override |
| `<leader>qs/qS/ql/qd` | — (AstroNvim sessions were `<leader>S*`) | persistence sessions | `<leader>Ss` / `SS` / `Sl` / `Sd` | Moved |
| `<leader>S` | sessions group (AstroNvim) | select scratch buffer | sessions; scratch select → `<leader>bS` | Moved |
| `<leader>.` | set cwd to file dir | toggle scratch buffer | set cwd (old); scratch toggle → `<leader>bs` | Moved |
| `<leader>n` | new file | notification history | new file (old); notification history → `<leader>fn` (AstroNvim default key for notifications) | Moved |
| `<leader>fn` | notifications | new file | notification history | LazyVim override |
| `<leader>ft` | terminal list | terminal (root dir) | terminal list (old); root terminal on `<leader>tf` | LazyVim override |
| `<leader>t*` | terminals (`tf`/`th`/`tv`/`tl`/`tp`/`tP`) | neotest (test.core) | terminals (old) | LazyVim override |
| neotest keys | `<leader>T*` | `<leader>t*` | `<leader>T*` (old layout: `Tt` nearest, `Tf` file, `Tp` project, …). LazyVim-only actions (attach, run last, stop, watch) not mapped | Moved |
| `<leader>r*` | REPL prefix (iron / R / quarto) | refactoring.nvim | REPL (old); refactoring → `<leader>R*` | Moved |
| `<leader>o*` | orgmode prefix | overseer (`ow`, `oo`, `ot`) | orgmode (old); overseer on `<leader>m*` (old) | LazyVim override |
| `<leader>gG` | Neogit | lazygit (cwd) / gitui extra | Neogit (old); `util.gitui` extra removed | LazyVim override |
| `<leader>gB` | `:Git blame` (fugitive — not installed, so broken) | snacks git browse | git browse (LazyVim); blame via gitsigns `<leader>ghB` / `<leader>gb` | Fixed / Changed |
| `<leader>gI` / `<leader>gP` | snacks gh issues / PRs | snacks gh issues (all) / PRs (all) | LazyVim's (also `<leader>gi`, `<leader>gp` for open ones) | Changed (superset) |
| `<leader>br` / `<leader>bl` | move buffer left / right | close buffers right / left | move buffer (old); close right/left on `<leader>bR` / `<leader>bL` (old) | LazyVim override |
| `<leader>uf` / `<leader>uF` | buffer / global autoformat | global / buffer | buffer / global (old order) | LazyVim override |
| `<leader>E` | toggle focus neo-tree ↔ previous window | neo-tree (cwd) | toggle focus (old); cwd explorer on `<leader>fE` | LazyVim override |
| `<leader>aa` | toggle Antigravity | toggle sidekick CLI | Antigravity (old); toggle CLI on `<leader>a<CR>` / `<leader>aA` (old) | LazyVim override |
| `<C-.>` | toggle CLI (x, t, i) | focus CLI (n, t, i, x) | **toggle** CLI in n, t, i, x | Changed (normal mode added) |
| `<Tab>` (normal) | NES jump/apply, else `:Oil` | NES jump/apply, else `<Tab>` | NES, else `:Oil` (old) | LazyVim override |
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
| `<F7>` | dap terminate (user) **and** AstroNvim terminal toggle | — | dap terminate (the old effective mapping); terminal toggle on `<C-'>` / `<C-/>` | Changed |
| `X` | astrocoreX sets `:x<CR>`, then raw.lua sets `<nop>` (loads later and wins) | — | `<nop>`, the old *effective* behaviour. **Open question:** if `:x` was intended, change it in keymaps.lua | Changed? |
| `q` in special buffers (help, qf, man, …) | `:quit!` | close window + delete buffer (`lazyvim_close_with_q`) | LazyVim's close_with_q (equivalent result, not duplicated). `C` and `<C-q>` extras kept | Changed (minor) |

### Conflicts found while implementing (detected by the tests / `:checkhealth which-key`)

| Key | Old / LazyVim | New behaviour | Type |
|---|---|---|---|
| `<leader>t*` (vim-table-mode defaults: `tm`, `tt`, `tfa`, `tdd`, …) | table-mode's default prefix `<leader>t` overlapped the terminal keys (`<leader>tf`, `<leader>td`) in the old config too | table-mode prefix **`<localleader>t`** (`\tm` toggle, `\tt` tableize, …) | Moved |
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
| aerial.nvim (`filter_kind` list) | outline.nvim (`editor.outline`, `<leader>cs`) | the old aerial keys were AstroNvim defaults (`<leader>lS`), not ported |
| vim-sandwich | mini.surround (`s*` mappings) | |
| codesettings.nvim | neoconf.nvim (`lsp.neoconf`) | both read `.vscode/settings.json`; neoconf also reads `.neoconf.json` |
| nvim-notify (timeout 0) | snacks notifier (timeout 1000, bottom-up) | the old nvim-notify was shadowed by snacks notifier anyway |
| toggleterm (`TermExec`, `toggle_term_cmd`) | `Snacks.terminal` via `lua/kraxli/term.lua` | affects visidata (iron, R `view_df`), `<leader>tP`, terminals, `utils.create_toggle_term` / `send_visual_lines_to_ipython*` |
| AstroNvim helper APIs (`astrocore.*`, `astrocore.buffer.*`, `astroui.get_icon/get_hlgroup`) | `lua/kraxli/astro.lua` compat layer on bufferline/Snacks/LazyVim | same names and signatures; heirline `astroui.status.*` not ported |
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
| noice.nvim (LazyVim default) | **disabled** → classic cmdline + blink cmdline completion | matches the old config (noice disabled). Noice's `<leader>sn*` keys disappear |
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
| texlab `<leader>lB` / `<leader>lF` | called `:TexlabBuild` / `:TexlabForward` (lspconfig names them `:LspTexlab*`); an `after/lsp` `on_attach` would also replace lspconfig's, which creates those commands | `:LspTexlabBuild` / `:LspTexlabForward` via LazyVim `servers.texlab.keys`; `after/lsp/texlab.lua` keeps only settings |
| telekasten `<leader>zfd` | `find_dialy_notes` (typo, function doesn't exist) | `find_daily_notes` |
| telekasten `<leader>zx` | `:PasteImg` (no such command) | `:PasteImage` (img-clip) |
| auto-save `condition` | true for **any** buffer with a filetype, including oil (`acwrite`) and other special buffers | only normal file buffers (filetype set and `buftype == ""`) |

## 5. Not carried over because they were inactive in the old config

These were in the reference repo but never ran: disabled (`enabled = false` / an `enabled` function
that is false here), in files that aren't loaded (`*.lua_`, `*.luaX`), or in the un-imported
`community.lua`. They are not ported, together with their keymaps, autocmds, commands and completion sources:

- **Disabled:** vim-slime + vim-slime-cells, codecompanion.nvim, neorg, vim-wakatime, neo-img,
  noice.nvim, none-ls, mason-null-ls, LuaSnip, org-bullets.nvim, nvim-metals.
- **Not loaded:** avante (`avanteX.lua_`, including the blink `avante_*` sources and `Avante` filetype
  entries), codeium, copilot-chat, minuet, nvim-orgmode (`orgmode-nvimX.luaX`), astrocommunity
  `pack.markdown` + `vimtex` (`community.lua`).
- `norg` filetype entries in the text/prose autocmds are dropped together with neorg.

## 6. Code organisation (no behaviour change)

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
- **German spell file**: `spelllang=de,en` needs `de.utf-8.spl`; it was copied from the AstroNvim data
  dir (`~/.local/share/nvim.astro/site/spell/`) to `~/.local/share/nvim/site/spell/`, so Neovim does
  not prompt to download it.
- **smart-splits v2**: `at_edge` moved to `move.at_edge`. The kitty integration is now the separate
  `smart-splits-nvim/backend-kitty` plugin (build `./kitten/install_relative_resize.lua` replaces the old
  `./kitty/install-kittens.bash`), selected with `mux.backend` and `warn_if_unusable = false`. It only
  activates in a kitty with `allow_remote_control` + `listen_on`; there is no `~/.config/kitty/kitty.conf`
  yet, so kitty⇄nvim pane navigation was not active in the old setup either.
- **`.env.*`** files get `filetype=sh` with priority 10 (Neovim now has a builtin `env` filetype that
  would win otherwise).

- `maplocalleader`: the old config used the AstroNvim default `,`. The new config uses `\` (LazyVim
  default, used by LazyVim extras and the R.nvim which-key groups). All old custom maps use
  `<leader>`, except R.nvim's internal `<localleader>` maps and object-browser keys.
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
  - To get the old literal-by-default search for a single pattern, start it with `\V` ("very nomagic"),
    e.g. `/\Va.b*c`. `\M` gives exactly the old nomagic rules for that pattern.
  - Plugin regexes (vim.regex, `vim.fn.search`, `matchstr`, … in grug-far, telekasten, bullets,
    flash, …) now run with the semantics they were written for.
