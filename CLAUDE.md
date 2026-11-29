# CLAUDE.md — Neovim config (LazyVim) migrated from AstroNvim

This directory (`~/.config/nvim`) is a **LazyVim** config (LazyVim v16, Neovim 0.12).
It replaces kraxli's older **AstroNvim v6** config. This file says how options, keymaps,
autocommands and plugins from the old config are carried over, and which ones are not.
Use the `neovim` skill (`~/.claude/skills/neovim`) for general LazyVim/Neovim API questions.

## Ground rules

- **Reference config (read-only):** `~/.config/nvim-reference-astro`
  (upstream: https://github.com/kraxli/AstroNvimUser). `~/.config/nvim-astro` is an identical copy.
  Never edit either of them.
- **Never `git commit` or `git push`** (in this repo or any other) unless the user explicitly asks.
- **Follow LazyVim conventions:**
  - Options and globals go in `lua/config/options.lua`.
  - **Plugin-specific keymaps (and the autocmds that create them) live in that plugin's file under
    `lua/plugins/`**, never in `lua/config/keymaps.lua` / `autocmds.lua`. See "Where keymaps live".
  - `lua/config/keymaps.lua` / `autocmds.lua` only hold mappings and autocmds that work without any
    plugin (plus overrides of LazyVim's *core* keymaps).
  - Plugin specs go in `lua/plugins/*.lua`. Plugin-specific keys belong in the spec's `keys`.
  - Don't edit `~/.local/share/nvim/lazy/LazyVim`. Override it from `lua/plugins/`.
  - Extend lists with `opts = function(_, opts) ... end`.
- **Translate AstroNvim idioms:**

  | AstroNvim | LazyVim / plain Neovim |
  |---|---|
  | `astrocore.mappings` | `vim.keymap.set` / `keys` |
  | `astrocore.autocmds` | `nvim_create_autocmd` in an augroup named `kraxli_<name>` |
  | `astrocore.options` | `vim.opt` / `vim.g` |
  | `astrocore.commands` | `nvim_create_user_command` |
  | `astrocore.filetypes` | `vim.filetype.add` |
  | `astrocore.extend_tbl` | `vim.tbl_deep_extend("force", …)` |
  | `astrocore.list_insert_unique` | `LazyVim.extend` / `vim.list_extend` + dedup |
  | `astrocore.patch_func(orig, fn)` | a local wrapper |
  | `astrocore.cmd(...)` | `vim.system(...):wait()` |
  | `astrocore.buffer.close/wipe` | `Snacks.bufdelete()` |
  | `astrocore.notify` | `vim.notify` |
  | `astroui.get_icon` | `LazyVim.config.icons` / literal glyph |
  | `require("astrocore").toggle_term_cmd` / toggleterm `TermExec` | `Snacks.terminal(cmd, opts)` |
  | event `User AstroFile` | event `LazyFile` |

- **Scope: only port what was active.** Skip:
  - plugins that are **disabled** in the reference (`enabled = false`, or an `enabled`/`cond`
    function that is false on this machine);
  - specs that are **not in a loaded `.lua` file**: `*.lua_`, `*.luaX`, commented-out specs, and
    `lua/community.lua` (its `import` is commented out in `lazy_setup.lua`, so the astrocommunity
    markdown/vimtex packs were never active).

  This also applies to their keymaps, autocmds, helper code, completion sources and filetype entries.
  The full exclusion list is under "Not ported". (User decision: disabled plugins are left out
  entirely, not even as `enabled = false` stubs.)
- **Keep the `enabled` flags and the OS-specific logic of everything that is ported.** See
  "Enable flags and OS-specific behaviour".
- **Every deviation from the old behaviour** (moved, dropped or changed keymaps, replaced plugins,
  bug fixes) must be recorded in `DEVIATIONS.md`. Keep that file in sync when you change something.
- **Verify after each step:**
  - `nvim --headless "+Lazy! sync" +qa`
  - `nvim --headless "+checkhealth lazy" +qa`
  - Look for duplicate or overlapping keymaps: in nvim run `:verbose map <lhs>`, or use the
    `<leader>sk` picker.
  - Start nvim on a `.py`, `.R`, `.qmd`, `.md` file and on a directory, and check `:messages`.

## Target layout

```
init.lua                      -- unchanged (require("config.lazy"))
lazyvim.json                  -- extras (see "Extras")
spell/                        -- copy from reference: en.utf-8.add(.spl), en.utf-8.sug, mthesaur.txt
after/lsp/*.lua               -- copied/adapted from reference (see "LSP")
after/queries/markdown/*.scm  -- copy verbatim from reference
lua/user/                     -- copy from reference (kraxli's personal dirs: dirGdrive, dirPkd, vim.g.dirPkd, ...)
lua/config/{options,keymaps,autocmds,lazy}.lua
lua/kraxli/                   -- ported helper modules (namespaced to avoid clashing with plugin modules)
  utils.lua                   -- ALL functions of reference lua/utils.lua (see "Helper functions")
  astro.lua                   -- compat layer: the AstroNvim helper APIs the old config used, reimplemented on LazyVim/Snacks/Neovim
  confirm_popup.lua           -- verbatim from reference (popup replacement for vim.fn.confirm)
  vimfuncs.lua                -- vim.cmd blocks: Header_promote/Header_demote/NumberedList (from raw.lua)
  commands.lua                -- user commands + cnoreabbrevs (from commands.lua and raw.lua)
  iron.lua                    -- REPL helpers (visidata, file_run, df_head, ...) from iron-nvimX.lua, as module functions (no globals)
  term.lua                    -- terminal helpers replacing toggleterm (open/toggle/send-to-terminal on Snacks.terminal)
  os.lua                      -- is_win / is_unix / is_mac (single source for all OS checks)
lua/plugins/*.lua             -- one file per plugin/topic, named like the reference where sensible
tests/                        -- see "Tests"
  run.sh                      -- runs unit + integration suites, non-zero exit on failure
  harness.lua                 -- tiny describe/it/eq runner (no plugin dependency)
  unit/*_spec.lua             -- pure helpers, run with `-u NONE` (fast, no plugins)
  integration/*_spec.lua      -- full config loaded (keymaps, extras, options, autocmds)
```

- Delete the starter `lua/plugins/example.lua`.
- `lua/user/settings.lua` defines globals such as `dirGdrive`, `dirPkd` and `vim.g.dirPkd`.
  `options.lua` loads it with `pcall(require, "user.settings")`, followed by
  `dir_vd_temp = "~/.vd_temp/"` (from `global_vars.lua`).

## Implementation status (implemented 2026-11-28)

The config is implemented. `tests/run.sh` passes (unit + integration), and `:checkhealth which-key` reports
no overlapping or duplicate keymaps. Actual plugin files (they differ slightly from the suggested names below):

| File | Contents |
|---|---|
| `snacks.lua` | snacks opts/keys, terminals, spelling, image hover, lazygit Esc, which-key groups |
| `bufferline.lua`, `persistence.lua`, `smart-splits.lua`, `flash.lua`, `gitsigns.lua`, `trouble.lua` | as named |
| `colorscheme.lua` | catppuccin + LazyVim colorscheme |
| `mini.lua` | mini.surround, mini.move, mini.snippets, mini.icons, mini.ai (`ak`) |
| `oil.lua`, `neo-tree.lua`, `grug-far.lua` (+ `lua/kraxli/grug.lua`) | as named |
| `sidekick.lua`, `blink.lua` (blink + copilot.lua + extra sources) | AI / completion |
| `iron.lua`, `r.lua`, `quarto.lua`, `uv.lua`, `venv-selector.lua`, `dap.lua` | REPL / data science |
| `lsp.lua` (lspconfig + mason), `conform.lua`, `lint.lua`, `treesitter.lua`, `sql.lua` (DBUI key) | language tooling |
| `neotest.lua`, `refactoring.lua`, `overseer.lua` | LazyVim extras remapped |
| `org.lua`, `obsidian.lua` (was telekasten; + `lua/kraxli/notes.lua`), `writing.lua`, `prose-mode.lua` | notes / writing |
| `git.lua` (neogit + codediff), `quickfix.lua` (quicker), `neogen.lua`, `editing.lua` (easy-align, rainbow, matchup), `misc.lua`, `json5.lua`, `auto-save.lua` | misc |

Decisions made during implementation (all in DEVIATIONS.md): vim-table-mode prefix `<localleader>t`,
DBUI on `<leader>Du`, quarto runner keys win over iron keys in quarto buffers, telekasten insert `]]`
only in markdown, overseer v2 command replacements. Group keys use a `+…` description (which-key convention,
and the keymap test relies on it).

### Later user decisions (2026-11-29)

ruff is the only Python formatter/import sorter (no black/isort, `formatting.black` extra removed); marksman is
the only markdown LSP (`markdown_oxide = { enabled = false }`); uv.nvim is the only venv manager
(venv-selector disabled, `<leader>vv` → uv venv picker); noice hides basedpyright progress messages
(`lua/plugins/noice.lua`); markdown preview = markdown-preview.nvim only (render-markdown disabled, no
markmap/glow); commenting = LazyVim default (mini-comment extra removed); project/cwd = the `kraxli_autochdir`
autocmd only (util.project extra removed, `<leader>fp` = snacks projects picker with the same markers, uv.nvim
commands use the current project root); git = lazygit with all LazyVim keys (the user's main git tool) +
Neogit on `<leader>gN`/`<S-Tab>`/`<leader>gn` + codediff + gitsigns + snacks gh pickers (util.gh extra removed).
quickfix = quicker.nvim only (nvim-bqf removed, `-`/`|` split keys kept, preview via `<leader>sq`);
notes = obsidian.nvim configured like the old telekasten (`lua/plugins/obsidian.lua` + `lua/kraxli/notes.lua`,
same `<leader>z` keys, folders, file names, templates and plain links; telescope and telekasten removed).
org = org.nvim default keymaps except `open_at_point = { "<CR>", "gx" }`.
legacy cleanup (DEVIATIONS §5d): Micah's filetypes/inlay toggle/`<C-BS>` and LazyVim-redundant settings removed,
`<leader>qq` back, `lua/kraxli/astro.lua` only serves oil.lua, the `q`-close autocmd lives in `snacks.lua`.
The "Filetypes" section and the astro/`<leader>qq` rows below are superseded by this.
Open: blink insert ghost text + copilot ghost text overlap (left as is for now).

## Extras (`lazyvim.json`)

Edit the `extras` list, or use `:LazyExtras`.

- **Remove**, because they conflict with the old behaviour or duplicate another plugin:

  | Extra | Reason |
  |---|---|
  | `editor.fzf`, `editor.telescope` | The old config used the snacks picker. Two picker extras conflict. |
  | `coding.luasnip` | The old config used mini.snippets and disabled LuaSnip. |
  | `editor.mini-files` | oil.nvim is the file editor. |
  | `editor.mini-diff` | The old config used gitsigns (`numhl`). mini-diff disables gitsigns. |
  | `editor.illuminate` | `snacks.words` (LazyVim default) already gives reference highlighting plus `]]`/`[[`. |
  | `lsp.none-ls` | Explicitly disabled in the old config (`plugins/disabled.lua`). conform + nvim-lint cover it. |
  | `ui.alpha` | The old config used the snacks dashboard (LazyVim default). |
  | `util.gitui` | gitui is not installed, and it takes `<leader>gg`/`<leader>gG`. The old config used lazygit + Neogit. |

- **Add:**
  - `editor.snacks_picker`, and set `vim.g.lazyvim_picker = "snacks"`.
  - `ai.copilot`, and set `vim.g.ai_cmp = false`, giving copilot.lua ghost-text suggestions like the old copilot-lua config.
  - `test.core` (neotest). Its keys are remapped to `<leader>T`, see "Keymaps".
- **Keep** the remaining extras. Some are reconfigured below:
  - `ai.sidekick`
  - `coding.mini-comment`, `coding.mini-snippets`, `coding.mini-surround`, `coding.neogen`
  - `dap.core`, `dap.nlua`
  - `editor.mini-move`, `editor.neo-tree`, `editor.outline`, `editor.overseer`, `editor.refactoring`
  - `formatting.black`, `formatting.prettier`
  - `lang.cmake`, `lang.docker`, `lang.git`, `lang.json`, `lang.markdown`, `lang.python`, `lang.r`,
    `lang.sql`, `lang.tex`, `lang.toml`, `lang.yaml`
  - `lsp.neoconf`
  - `ui.mini-indentscope`, `ui.treesitter-context`
  - `util.gh`, `util.project`, `util.rest`
- Don't add `lang.julia`, `lang.scala` or `lang.clangd`. `julia`, `cs`/`coursier` and `clangd` are not
  installed, and the old config only enabled them when those executables existed.

## Options (`lua/config/options.lua`)

Start with `pcall(require, "user.settings")` and `dir_vd_temp = "~/.vd_temp/"`.

Globals:
```lua
vim.g.mapleader = " "            -- AstroNvim default; LazyVim same
vim.g.maplocalleader = "\\"      -- LazyVim default; the old config did not set it (AstroNvim default ",")
vim.g.autoformat = false         -- old init.lua forced this
vim.g.lazyvim_picker = "snacks"
vim.g.ai_cmp = false
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.root_spec = { { ".git", "pyproject.toml", "uv.lock", ".gitignore", "_darcs", ".hg", ".bzr", ".svn" }, "lsp", { "lua", "Makefile", "package.json" } }
vim.g.root_lsp_ignore = { "copilot", "julials" }
vim.g.python3_host_prog = kos.is_unix and "/usr/bin/python3" or "C:/ProgramData/Anaconda3-5.2.0/python.exe"  -- raw.lua, both branches (local kos = require("kraxli.os"); never name it `os`, which shadows Lua's os library)
```

Options:
```lua
conceallevel = 1, list = true,
listchars = { tab = "│→", extends = "⟩", precedes = "⟨", trail = "·", nbsp = "␣" },
showbreak = "↪ ", swapfile = false, wrap = true, relativenumber = false,
spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add",
thesaurus = vim.fn.stdpath("config") .. "/spell/mthesaur.txt",
splitkeep = "screen"   -- already LazyVim default
```

- Do **not** set `magic`. The old `magic = false` is dropped; Neovim's default `magic` stays on, as
  `:help 'magic'` recommends (see DEVIATIONS §7). For "very nomagic" searches, use `\V` in the pattern.
- Formatting is driven by conform (`formatexpr` is set by LazyVim; leave it).
- Windows only: port the PowerShell `shell*` options block from the old `init.lua` verbatim, guarded
  by `require("kraxli.os").is_win`.
- `showtabline` auto-hide: don't port. bufferline (LazyVim) already hides with one buffer.

## Filetypes (`vim.filetype.add` in options.lua)

Port the merged result of `astrocore.lua` and `astrocoreX.lua`. Where they disagree, astrocoreX wins.

- **Extensions:**
  - `mdx` → `markdown.mdx`
  - `nf`, `nf.test` → `nextflow`
  - `qmd`, `rmd`, `Rmd` → `quarto`
  - `j2`, `jinja`, `jinja2` → `jinja`
  - `yaml`/`yml` → a function returning `yaml.cfn` if the buffer contains `AWSTemplateFormatVersion:`, else `yaml`
- **Filenames:** `docker-compose.y(a)ml` → `yaml.docker-compose`
- **Patterns:**
  - `%.env%.[%w_.-]+` → `sh`
  - `.*%.pkr.*%.hcl` → `hcl.packer`
  - `.*/kitty/.+%.conf` → `bash`
  - `/tmp/neomutt.*` → `markdown`
  - the ansible `yaml.ansible` patterns (defaults/host_vars/group_vars/playbook(s)/roles/tasks/handlers/molecule)

## Autocommands (`lua/config/autocmds.lua`, augroups `kraxli_*`)

**Port:**

| Name | What it does |
|---|---|
| `kraxli_text_spell` | FileType `gitcommit, markdown, markdown.*, text, plaintex, quarto`: set `spelllang = "de,en"`. LazyVim's `lazyvim_wrap_spell` already sets wrap + spell; keep it. |
| `kraxli_term_insert` | `BufWinEnter, WinEnter, TermOpen` on `term://*`: `startinsert`. |
| `kraxli_q_close` | BufWinEnter on normal file buffers (`buftype == ""`, including empty-filetype scratch buffers): buffer-local `n` `q` = `Snacks.bufdelete()`. Special buffers keep LazyVim's `lazyvim_close_with_q`. See "Keymaps" for `Q`. |
| `kraxli_special_close` | FileType `qf, help, man, lspinfo, OverseerOutput, rdoc` + terminals: buffer-local `C` = `bd!` and `<C-q>` (n/i) = `quit!`. LazyVim's close_with_q already gives `q`; don't map it twice. |
| `kraxli_vd_cache` | TermClose: `rm -rf <dir_vd_temp>*` (Windows: `Remove-Item`). |
| `kraxli_text_files` | FileType `markdown, tex, text, org, quarto` (old `norg`/`Avante` entries dropped: neorg is disabled, avante is only in a `.lua_` file): buffer commands `Pandoc2Docx/Html/Pdf` (→ `kraxli.utils.pandoc2`), buffer keys `<leader>zh` / `<leader>zH` = `Header_promote()` / `Header_demote()`. |
| `kraxli_prose_diagnostics` | BufWinEnter/FileType `markdown, org, tex, text`: `vim.diagnostic.enable(false, { bufnr = buf })`. **Buffer-scoped.** The old code toggled diagnostics globally (bug, see DEVIATIONS). |
| `kraxli_inlay_insert` | InsertEnter: if inlay hints are enabled for the buffer, disable them and re-enable on InsertLeave (from astrolsp.lua). |
| `kraxli_term_esc` | **Plugin-specific, so it goes in the plugin files.** `sidekick.lua`: FileType `sidekick_terminal` → buffer-local `t` `<Esc>` = `<Esc>` (`nowait`). `snacks.lua`: TermOpen when the buffer name contains `lazygit` → same. |
| `kraxli_autochdir` | BufEnter on normal file buffers: `vim.fn.chdir(LazyVim.root())` when it differs from cwd. This replicates AstroNvim `rooter.autochdir = true`. Important: iron/uv.nvim detect `uv.lock` from `getcwd()`. |

**Plugin-specific autocmds.** These go in the plugin's file (in the spec's `init`, so they exist
before the plugin lazy-loads; use an augroup `kraxli_<plugin>`), **not** in `lua/config/autocmds.lua`:

| Autocmd | File |
|---|---|
| oil start/settings/OilActionsPost | `oil.lua` |
| `kraxli_mini_snippets_stop`: on `User MiniSnippetsSessionStart`, a one-shot `ModeChanged *:n` that stops all sessions. Only add it if LazyVim's mini-snippets extra doesn't already do this. | `mini-snippets.lua` |
| org list continuation (`<CR>` insert / `o` normal) | `org.lua` |
| prose-mode auto-capitalisation (InsertCharPre) | `prose-mode.lua` |
| iron / R / quarto / markdown-preview / bullets FileType keymaps | their plugin files (see "Where keymaps live") |

**Don't port:**
- `auto_spell` wrap/spell: covered by `lazyvim_wrap_spell`.
- `autohide_tabline`: bufferline does it.
- `cache_colorscheme`: the old `init.lua` overrode it with `catppuccin-macchiato` anyway.
- `auto_org_files`, `auto_neo_tree`: empty callbacks.
- `clangd_extensions`, `sqls_attach`, `nvim_vtsls`: those servers are not used.

## Keymaps

### Where keymaps live

**Rule:** a mapping that calls a plugin (`require("<plugin>")`, `Snacks.*`, a plugin `:Command`,
`<Plug>(…)`) is defined in **that plugin's file** in `lua/plugins/`. Prefer the spec's `keys`, which also
lazy-loads the plugin. Use these mechanisms:

| Kind | How |
|---|---|
| Global plugin key | `keys = { { "<lhs>", fn, mode = …, desc = … } }` in the spec |
| Disable/override a LazyVim plugin key | same file, `keys = { { "<lhs>", false } }` / same lhs+mode with a new rhs (the spec merges with LazyVim's) |
| Buffer-local key for some filetypes (iron, R, quarto, markdown-preview, bullets, org, …) | a `FileType` autocmd created in the spec's `init` (augroup `kraxli_<plugin>`), mapping with `{ buffer = ev.buf }` |
| Plugin-internal keys (oil, neo-tree, blink, grug-far, trouble, codediff, overseer task list, snacks terminal win, …) | the plugin's own `opts` keymap tables |
| LSP-attached keys (`<leader>l*`, `gD`, `K`) | `nvim-lspconfig` `opts.servers["*"].keys` (with `has = "<capability>"`) in `lsp.lua`; texlab keys in `after/lsp/texlab.lua` `on_attach` |
| which-key groups | the same file, as `{ "<prefix>", "", desc = "+Group" }` in `keys`, or `wk.add({ …, buffer = ev.buf })` inside the FileType callback for buffer-local groups |

`lua/config/keymaps.lua` contains **only**:
- plugin-free mappings: editing, motions, terminal-mode escapes, abbreviations, text objects, `kraxli.*` helpers;
- overrides/deletions of LazyVim **core** keymaps (those defined in `lazyvim/config/keymaps.lua`).

**Assignment of plugin keymaps to files** (file names are suggestions; one file per plugin/topic):

| File | Keymaps |
|---|---|
| `snacks.lua` | `<leader>f*` extras (`fj`, `fs`, `f/`, `fu`, `fx`, `fo`, `ft` terminal list, `fS`, `fn` notifications), `<leader>n` override (new file is plain, see below), `<leader>b.`/`<leader>bf` buffer picker, `<leader>bs`/`<leader>bS` scratch (+ disable LazyVim `<leader>.`/`<leader>S` scratch keys), `<leader>i` image hover, `z=`/`=z`/`]z`/`[z` spelling picker, insert `<C-D>` bufdelete, terminals `<leader>tf/th/tv/tl/tP`, `<C-'>`, `]]`/`[[` in `t` mode, lazygit `<Esc>` passthrough autocmd |
| `bufferline.lua` | `<leader>br`/`<leader>bl` move, `<leader>bR`/`<leader>bL` close right/left, `<C-PageDown>`/`<C-PageUp>` cycle |
| `persistence.lua` | disable `<leader>qs/qS/ql/qd`, add `<leader>Ss/SS/Sl/Sd` |
| `smart-splits.lua` | `<C-h/j/k/l>`, `<C-Up/Down/Left/Right>` |
| `flash.lua` | disable `s`/`S`, add `gs`/`gS` |
| `mini-surround.lua`, `mini-move.lua` | their `mappings` opts |
| `oil.lua` | global `<Tab>` (NES-or-Oil), oil buffer keys |
| `neo-tree.lua` | `<leader>E` toggle focus, window mappings |
| `sidekick.lua` | all `<leader>a*`, `<C-.>`, disable the extra's normal `<tab>`, insert `<M-CR>` inline-completion accept, sidekick `<Esc>` passthrough autocmd |
| `copilot.lua`, `blink.lua` | suggestion keymap, blink insert/cmdline keymaps, copilot blink keys |
| `iron.lua` | `<leader>rP`, `<leader>tp` (IronRepl), FileType python/quarto `<leader>r*` + which-key groups |
| `r.lua` (R.nvim) | `hook.on_filetype` maps, FileType r/rmd/rnoweb autocmds, `<leader>td` dput |
| `quarto.lua` | FileType quarto/markdown `<leader>q*`, `<leader>r*` runner keys |
| `uv.lua`, `venv-selector.lua` | `<leader>v*` |
| `lsp.lua` (nvim-lspconfig) | `<leader>l*` LSP keys, `gD` |
| `conform.lua` | `<leader>lf` (`:Format`), `<leader>lI`, the `:Format` command |
| `dap.lua` | F-keys |
| `neotest.lua` | disable `<leader>t*`, add `<leader>T*` |
| `refactoring.lua` | remap `<leader>r*` → `<leader>R*` |
| `overseer.lua` | disable `<leader>o*`, add `<leader>m*` + commands |
| `org.lua` | `<leader>o*`, `:OrgActions` |
| `telekasten.lua` | `<leader>z*` (except `zt`/`zh`/`zH`/`zw`), `<c-space>` (n, v), insert `]]` |
| `writing.lua` (bullets, markdown-preview, img-clip, abolish, …) | bullets `<leader>zt` (n, v) + its custom mappings, markdown-preview `<leader>V` + `Pv`/`Pc`/… commands, img-clip `<leader>P` |
| `neogit.lua`, `codediff.lua`, `grug-far.lua`, `quicker.lua`, `neogen.lua`, `easy-align.lua`, `rainbow-delimiters.lua`, `prose-mode.lua` | `<leader>gG`/`gn`/`<S-Tab>`; `<leader>D*`; `<leader>s*` grug variants + `]S`/`[S`; `<leader>xq/xl`; `<leader>A*`; `ga`; `<leader>u(`; prose buffer maps |

### Leader prefix allocation (resolves AstroNvim ↔ LazyVim clashes)

| Prefix | Owner | Notes |
|---|---|---|
| `<leader>a` | AI / sidekick | old layout wins over LazyVim's sidekick keys (see below) |
| `<leader>A` | neogen annotate | `A<CR>` current, `Ac` class, `Af` func, `At` type, `AF` file (`<leader>cn` from LazyVim stays) |
| `<leader>b` | buffers | `b.`/`bf` buffer picker, `bR`/`bL` close right/left, `br`/`bl` **move** buffer prev/next (overrides LazyVim's close-right/left), `bs`/`bS` scratch (moved from `<leader>.`/`<leader>S`) |
| `<leader>c` | code (LazyVim) | AstroNvim's `<leader>c` close-buffer is NOT ported; `<leader>cp` markdown preview (LazyVim lang.markdown, same as old) |
| `<leader>d` | debug (LazyVim dap.core) | plus F-keys below |
| `<leader>D` | codediff | `D<CR>` open, `Dh` file history, `DH` branch history, `Do` vs origin |
| `<leader>e` / `<leader>E` | neo-tree | `E` = toggle focus neo-tree ↔ previous window (old); LazyVim's cwd explorer stays on `<leader>fE` |
| `<leader>f` | find (snacks) | adds `fj` jumps, `fs` spelling, `f/` buffer lines, `fu`/`fx` resume, `fo` smart, `ft` **terminal list** (overrides LazyVim terminal), `fS` colorschemes, `fn` **notification history** (overrides LazyVim new file) |
| `<leader>g` | git | all LazyVim lazygit keys (`gg` root, `gG` cwd) + LazyVim's snacks git pickers; **`gN` Neogit** (moved from old `gG`), `gn` Neogit commit, `gi/gI/gp/gP` snacks gh (LazyVim, same as old `gI`/`gP`) |
| `<leader>i` | snacks image hover | closes on CursorMoved |
| `<leader>l` | **LSP** (AstroNvim layout) | `lf` format (`:Format`), `lI` ConformInfo, `lu` references, plus AstroNvim defaults `la` action, `lr` rename, `lR` references, `ls` doc symbols, `lG` workspace symbols, `ld` line diag, `lD` diagnostics picker, `li` LspInfo, `lh` signature; texlab: `lB` build, `lF` forward search (buffer-local). LazyVim's `<leader>l` (Lazy) moves to `<leader>pl` |
| `<leader>m` | overseer | `ma` quick action, `mi` info, `mk` Compile, `mK` AutoCompile, `m<CR>` toggle, `mp` Present, `mr` run, `mv`/`mV` ViewOut, `mw` WatchRun. Remove LazyVim overseer `<leader>ow/oo/ot` |
| `<leader>n` / `<leader>N` | new file / new tab | old; overrides LazyVim notification history (→ `<leader>fn`) |
| `<leader>o` | orgmode | org.nvim **default** keymaps (`oa` agenda, `oc` capture, `ot` tags, `os` schedule, … ; `cit`/`ciT` TODO state, `<CR>`/`gx` open at point) + global `oo` gtd-actions file (org's default `<leader>oo` open-at-point is left out) |
| `<leader>p` | packages | `pl` Lazy, `pu` Lazy update, `pS` Lazy sync, `pm` Mason |
| `<leader>P` | img-clip paste image | |
| `<leader>q` | **quarto (buffer-local)** | `qp` preview, `qc` close, `qu` update, `qa` activate, `qh` help, `qd` diagnostics. Delete LazyVim `<leader>qq` and persistence `<leader>qs/qS/ql/qd` |
| `<leader>Q` | quit all with popup | `require("kraxli.confirm_popup").quit_all()` |
| `<leader>r` | **REPL (buffer-local per ft)** | iron (python, quarto), R.nvim (r/rmd/rnoweb), quarto runner; global `<leader>rP` python backend picker |
| `<leader>R` | refactoring | all LazyVim `<leader>r*` refactoring keys moved here (`Rs`, `Ri`, `RP`, `Rp`, `Rc`, `Rf`, `RF`, `Rx`) |
| `<leader>s` | search (LazyVim) + grug-far | grug-far: `sr` workspace (LazyVim), `se` this filetype, `sf` this file, `sx` replace word under cursor, x-mode `sr` selection, x-mode `sS` within selection; `]S`/`[S` next/prev grug-far match |
| `<leader>S` | sessions (persistence) | `Ss` restore cwd, `Sl` last, `SS` select, `Sd` don't save (AstroNvim layout) |
| `<leader>t` | terminals | `tf` float, `th` horizontal, `tv` vertical, `tl` lazygit, `tp` IronRepl, `tP` ipython float, `td` R dput (R buffers). Remove LazyVim neotest `<leader>t*` keys |
| `<leader>T` | neotest | `Tt` nearest, `Td` debug nearest, `Tf` file, `Tp` project, `T<CR>` summary, `To` output, `TO` panel |
| `<leader>u` | UI toggles (LazyVim) | **`uf` = buffer, `uF` = global** autoformat (old order, swapped vs LazyVim); `uW` clear trailing whitespace; `uo` only window; `uv` vsplit; `u(` rainbow delimiters |
| `<leader>v` | python env | `vv` VenvSelect, `vi` UVInit, `vM` add defaults, `vD` delete project, `vu` uv commands picker + uv.nvim's own `<leader>v*` keys |
| `<leader>V` | markdown preview (buffer-local) | |
| `<leader>w` | windows (LazyVim) | AstroNvim `<leader>w` save is NOT ported |
| `<leader>x` | diagnostics/lists | Trouble keys = LazyVim; `xq`/`xl` → quicker.nvim toggles |
| `<leader>y` | yank paths | `ya` absolute, `yr` relative |
| `<leader>z` | notes / text | telekasten `z*`, `zh`/`zH` headers, `zt` checkbox (bullets/utils), `zw` clear trailing whitespace, `zb` bullet |
| `<leader>.` | set cwd to file dir | old; overrides LazyVim scratch (→ `<leader>bs`) |
| `<leader><CR>` | jump to next `<++>` template | |

### Global keymaps (`lua/config/keymaps.lua`, plugin-free only)

Everything in this section works without any plugin. Plugin keys from the old config (spelling picker,
bufferline cycling, terminals, smart-splits, telekasten `<c-space>`, `<C-D>` bufdelete, `<M-CR>`, …)
are listed in the "Where keymaps live" table and go in those plugin files.

**Delete these LazyVim *core* keymaps** (they are defined in `lazyvim/config/keymaps.lua`, so they are
deleted here with `pcall(vim.keymap.del, …)`):
- `<C-s>` in `i, x, n, s`. The old config deliberately left `<C-s>` to native signature help.
- `<leader>l` (Lazy) → re-add as `<leader>pl`, plus `<leader>pu` (Lazy update) and `<leader>pS` (Lazy sync).
  `<leader>pm` (Mason) goes in the mason spec.
- `<leader>fn` (new file) → re-add as plain `<leader>n` (`:enew`) and `<leader>N` (`:tabnew`).
- `<leader>ft` (terminal), `<leader>qq`.
- `<leader>uf` / `<leader>uF`: re-create swapped with `LazyVim.format.snacks_toggle(true):map("<leader>uf")`
  and `LazyVim.format.snacks_toggle():map("<leader>uF")`.
- `<A-j>` / `<A-k>` in **insert** mode only. The blink `<M-j>/<M-k>` copilot keys fall back to them.
- LazyVim **plugin** keys (bufferline `<leader>br/bl`, persistence, scratch, overseer, neotest, refactoring,
  flash, sidekick, …) are disabled in the respective plugin file with `keys = { { "<lhs>", false } }`,
  never here.

**Normal mode:**

| Key | Action |
|---|---|
| `q` | disabled (`<nop>`). Buffers get `q` = close via the autocmd. |
| `Q` | `q` (record macro) |
| `gQ` | `@q` |
| `q:` | `:` |
| `c:` | `q:` (cmdline window) |
| `X` | see DEVIATIONS (effective old behaviour: `<nop>`) |
| `-` / `+` | `<C-x>` / `<C-a>` (x mode: `g<C-x>` / `g<C-a>`) |
| `diw` | `diwx` |
| `<M-Right>` | `<C-i>` (n and i) |
| `<M-Left>`, `<M-BS>` | `<C-o>` (n and i) |
| `<F3>` | `kraxli.utils.sys_app_open()` (all modes `""`) |
| `<F4>` | insert date `%Y-%m-%d` (n: `=strftime("%Y-%m-%d")<CR>P`; i: `<C-R>=strftime(...)`) |
| `<C-z>` | `:undo` |
| `<Up>/<Down>/<Left>/<Right>` | **not** disabled (the old `false` only removed AstroNvim maps; native arrows stay) |
| `zb` / `sb` | bold word (surround the `iw` text with `**`) |
| `zi` | italic word (surround with `_`) |

`zb`/`sb`/`zi` are implemented directly (e.g. `ciw**<C-r>"**<Esc>`), not via a surround plugin.

**Visual mode:**
- `zb` / `sb` / `zi`: same as normal mode, applied to the selection.
- `<C-c>`: `y` (v and x).

**Insert mode:**
- `jj` / `jk`: `<Esc>`.
- `<S-Tab>`: literal tab (`<C-V><Tab>`). Blink's `<S-Tab>` falls back to it.

**Insert abbreviations** (`ia`, expr):

| Abbrev | Expands to |
|---|---|
| `mktmpl` | `<++>` |
| `ldate` | `%Y/%m/%d %H:%M:%S -` |
| `ndate` | `%Y-%m-%d` |
| `xdate` | `%m/%d/%y` |
| `fdate` | `%B %d, %Y` |
| `Xdate` | `%H:%M` |
| `Fdate` | `%H:%M:%S` |

**Text objects** (o + x):
- `il` / `al` (line), only when `vim.fn.has("nvim-0.13") == 0`.
- `ak` = `@block.outer` treesitter textobject. Add it to LazyVim's mini.ai `custom_textobjects` via
  `ai.gen_spec.treesitter({ a = "@block.outer", i = "@block.inner" })`, or skip it if mini.ai's
  built-in `o` already covers it (→ DEVIATIONS).
- Don't port the `i_`/`a_` … `i?`/`a?` pair objects. mini.ai provides these for every punctuation character.

**Terminal mode (`t`):**
- `<Esc>`, `jj`, `<C-n>`, `<C-BS>`: `<C-\><C-n>`.
- `<C-q>`: `<C-\><C-n>:q<CR>`.
- `<C-x>`: `<C-\><C-n>:bd!<CR>`.
- The snacks terminal window must not swallow `<Esc>`: set
  `opts.terminal.win.keys = { term_normal = false }` (or equivalent) in `snacks.lua`, so the
  global map applies.
- sidekick and lazygit get Esc passed through by autocmds in `sidekick.lua` / `snacks.lua`.

**Plugin keys specified here, but defined in the plugin files:**

| Key | Action | File |
|---|---|---|
| `<leader>tf` | `Snacks.terminal(nil, { cwd = LazyVim.root(), win = { position = "float" } })` | `snacks.lua` |
| `<leader>th` / `<leader>tv` | terminal split below / vsplit right | `snacks.lua` |
| `<leader>tl` | `Snacks.lazygit()` | `snacks.lua` |
| `<leader>tP` | ipython float (`ipython --pylab -i --no-autoindent`, via `kraxli.term`) | `snacks.lua` |
| `<C-'>` (n, t) | toggle terminal. Keep LazyVim's `<C-/>` and `<leader>fT` | `snacks.lua` |
| `<leader>tp` | `:IronRepl` | `iron.lua` |
| `z=` / `=z` / `<leader>fs` | snacks spelling picker (`finder = "vim_spelling"`, `format = "text"`, `layout.preset = "vscode"`, `confirm = "item_action"`) | `snacks.lua` |
| `]z` / `[z` | `]S` / `[S` (noremap) then the spelling picker | `snacks.lua` |
| insert `<C-D>` | `Snacks.bufdelete()` (shadows native dedent, as before) | `snacks.lua` |
| `<C-PageDown>` / `<C-PageUp>` | `BufferLineCycleNext` / `Prev` | `bufferline.lua` |
| `<C-h/j/k/l>` | smart-splits move (overrides LazyVim's `<C-w>` maps; kitty-aware) | `smart-splits.lua` |
| `<C-Up/Down/Left/Right>` | smart-splits resize by 2 | `smart-splits.lua` |
| visual `<c-space>` | telekasten toggle_todo (v=true) | `telekasten.lua` |
| insert `<M-CR>` | accept `vim.lsp.inline_completion` if any, else `<M-CR>` (expr) | `sidekick.lua` (where the old config had it) |

**Clipboard and whitespace:**
- `<leader>ya`, `<leader>yr`: `kraxli.utils.copy_absolute_path()` / `copy_relative_path()`.
- `<leader>uW`, `<leader>zw`: `keeppatterns %substitute/\s\+$//e`.

### Command line (`c` mode)

**User decision (2026-11-28): the command line works as in LazyVim, not AstroNvim.**
- noice.nvim stays enabled (popup cmdline, messages, search). blink's cmdline completion uses LazyVim's
  settings (menu auto-shows for `:` only, ghost text, no preselect).
- Only the old **cmdline keymaps** are kept, applied to blink's cmdline: `<Up>`/`<C-k>` prev,
  `<Down>`/`<C-j>` next, `<Tab>` show/accept, `<Left>`/`<Esc>` cancel, `<CR>` fallback, `<Right>`
  accept ghost text / show_and_insert / cancel. They work the same in noice's popup cmdline.
- Notifications (snacks notifier) and LSP signature help use LazyVim's defaults (the old
  `timeout = 1000`, `top_down = false` and blink `signature.enabled = true` are dropped).
- The `q:`→`:` / `c:`→`q:` remaps and the cnoreabbrevs stay (they aren't UI).
- cnoreabbrevs go in `lua/kraxli/commands.lua` (plugin-free): `Q→q`, `Qa→qa`, `W→w`, `Wa→wa`,
  `ww→w!`, `wwa→wa!`, `X→x`, `Xa→xa`, `XA→xA`, `xx/Xx/XX→x!`, `xxa→xa!`, `qq→q!`, `qqa→qa!`, `ee→e!`.
  Keep them as real `cnoreabbrev <silent>` so they only expand at the start of the command line.
- User commands: see the next section.

## User commands (port all active ones)

The same rule as for keymaps applies:
- Plugin-free commands go in `lua/kraxli/commands.lua`. It is required from `lua/config/keymaps.lua`
  after `kraxli.vimfuncs`.
- Commands that call a plugin are created in **that plugin's file**. Use the spec's `cmd` for lazy
  commands the plugin provides itself. Create user-defined wrappers in `init` (if they must exist
  before the plugin loads; their callback then `require`s the plugin) or in `config`.
- Filetype-local commands (`nvim_buf_create_user_command`) go in the FileType autocmd that the old
  config used, in the same file as the related keymaps.

Use `vim.api.nvim_create_user_command` with a `desc` everywhere. Keep the exact old names, nargs and
range behaviour. Vimscript one-liners may stay as `vim.cmd("command! …")` where that is clearer
(e.g. `Number`).

### Global (`lua/kraxli/commands.lua`, from `commands.lua` + `raw.lua`)

| Command | Definition / note |
|---|---|
| `Q`, `Qa` | `:q`, `:qa` |
| `HeaderPromote`, `HeaderDemote` | `call Header_promote()` / `Header_demote()` (needs `kraxli.vimfuncs`) |
| `Number` | `-nargs=0 -range=%`: `<line1>,<line2>s/^\s*\zs/\=(line('.') - <line1>+1).'. '` (verbatim; magic-safe) |
| `WordCount` | `-range`: word count of the last visual selection. **Fix:** the old `feedkeys('gvg<c-g><esc>')` sent `<c-g>` literally. Use `vim.api.nvim_feedkeys(vim.keycode("gvg<C-g><Esc>"), "n", false)` (or `vim.fn.wordcount().visual_words` + notify) |
| `CopyPathAbs`, `CopyPathRel` | `kraxli.utils.copy_absolute_path()` / `copy_relative_path()` |
| `ShowPathAbs` | `kraxli.utils.show_absolute_path()` (now implemented) |
| `Pwd`, `CopyDir` | `kraxli.utils.copy_dir(false)` |
| `CopyDirQuotes` | `kraxli.utils.copy_dir(true)` |
| `Ids` | `:e <dirGdrive .. fileIds>` |
| `HelpVim` | `:e <g:dirOnedrive>VimWiki/VimCommands_learning_Vi_Vim.wiki` |
| `InstallLinux` | `:e <g:dirDbox>LinuxInstall/A_linux_mint_install_2025_woNvim.sh` |
| `InstallNvim` | `:e <g:dirDbox>LinuxInstall/nvim_install.sh` |
| `Bash`, `TBash` | `:e <g:dirOnedrive>SoftwareTools/Linux/Shell/bash_summary.sh` |
| `Plugins` | `:e /home/dave/.config/nvim/config/plugins.yaml` (verbatim; the file may not exist any more, so leave it) |
| `Cd2Pkd` | `:cd <g:dirPkd>` |
| `Cd2Nvim` | **Fix:** the old `:cd g:dirNvim` changed to a literal dir `g:dirNvim`. Use `vim.fn.chdir(vim.fn.stdpath("config"))` |
| `Cd2D` | `:cd <g:dirOnedrive>03_Coding/D` |
| `Cd2Python` | `:cd <g:dirOnedrive>03_Coding/Python` |

- The directory commands (from `Ids` to `Cd2Python`) depend on the `user.settings` globals. Only
  create them when `dirOnedrive`/`dirDbox`/`vim.g.dirPkd` are set, as in the old `environment ~= 'work'`
  guard (`environment` was never defined, so they were always created).
- Expand the paths at **call time** (the old ones used `execute(...)` at call time too).
- Not ported: `KeyMaps` (called a non-existent `utils#KeyMaps()`; use `<leader>sk`).

### Plugin commands (in the plugin's file)

| Command | File | Definition / note |
|---|---|---|
| `Nt`, `Nexplorer` | `neo-tree.lua` | `:Neotree position=current` |
| `E`, `O`, `Explorer` | `oil.lua` | `:Oil` (define in `init`; the callback requires oil) |
| `Format` | `conform.lua` | range-aware `require("conform").format({ async = true, range = … })` (old astrocore `commands.Format`) |
| `IronPythonSelect [backend]` | `iron.lua` | `nargs = "?"`, completion with the backend names; in spec `cmd` + created in `config` as before |
| `UVInit`, `UVAddDefaults`, `UVDeleteProject` | `uv.lua` | as in uv-nvimX.lua (`force = true` on `UVInit` to override uv.nvim's own) |
| `RSetWd` | `r.lua` | buffer-local in R buffers: `setwd("<file dir>")` via `require('r.send').cmd` (the old one was global but created on R FileType; make it buffer-local, same effect) |
| `OrgActions` | `org.lua` | `:e <g:dirPkd>/org/gtd-actions.org` |
| `Tk` | `telekasten.lua` | `:Telekasten` (define in `init`) |
| `Pandoc2Docx`, `Pandoc2Html`, `Pandoc2Pdf` | `lua/config/autocmds.lua` (`kraxli_text_files`; plugin-free) | buffer-local, `kraxli.utils.pandoc2(ext)` |
| `PreviewStart`, `Pv`, `PreviewClose`, `Pc` | `writing.lua` (markdown-preview) | buffer-local on FileType markdown/tex/text/org/quarto: `MarkdownPreview`, `MarkdownPreviewToggle`, `MarkdownPreviewStop` ×2 |
| `PreviewPick` | — | **not ported**: it ran `:LivePreview pick` from a plugin that isn't installed (broken before) |
| `OverseerWatchRun`, `AutoCompile`, `Compile`, `ViewOut`, `ViewOutAuto`, `Present` | `overseer.lua` | as in overseer.lua (old astrocore `commands`), adapted to the installed overseer API |
| `ProseMode`, `ProseModeOff`, `ProseModeToggle` | `prose-mode.lua` | as in prose_mode.lua (`nargs = "?"`, `complete = "buffer"` on Off/Toggle) |

Commands from plugins that are **not ported** (disabled / not loaded) are not created either.

## Plugins (`lua/plugins/*.lua`)

### Very important

**oil.nvim** (`oil.lua`). Port `oil.lua` fully:
- Lazy-start: if `argc()==1` and the arg is a directory or `oil-ssh://`, require oil in `init`.
  Add an augroup `oil_start` on BufNew that requires oil when editing a directory.
- Git-aware `is_hidden_file`: dotfiles hidden unless tracked, gitignored files hidden.
  Use `vim.system({...}):wait()` instead of `astrocore.cmd`. Clear the git-status cache by wrapping
  `require("oil.actions").refresh.callback`.
- Columns: simple (icon) ↔ detailed (permissions with r/w/x highlights, size, mtime, icon), toggled with `gd`.
- Other opts: `skip_confirm_for_simple_edits`, `prompt_save_on_select_new_entry = false`,
  `watch_for_changes`, `lsp_file_methods.autosave_changes = "unmodified"`, preview_win
  win_options, `is_always_hidden` for `..`.
- oil-local keys: `gd` toggle detail, `R` refresh, `<Tab>` close, `S` grug-far in current dir.
- Autocmds:
  - FileType `oil`: `vim.b.view_activated = false`.
  - `User OilActionsPost`: wipe buffers of deleted files with `Snacks.bufdelete({ buf = n, force = true })`.
- Winbar showing the oil dir: use `win_options.winbar = "%{v:lua.require('oil').get_current_dir()}"`.
  This replaces the heirline integration.
- Global `n` `<Tab>`: `require("sidekick").nes_jump_or_apply()` if it returns true, else `:Oil`.
  This replaces the LazyVim sidekick extra's `<tab>` normal-mode key; disable that one in the sidekick spec.
- neo-tree must not hijack directories: `filesystem.hijack_netrw_behavior = "disabled"`.

**iron.nvim** (`iron.lua` + `lua/kraxli/iron.lua`). Port `iron-nvimX.lua` fully:
- Loading: `ft = { "python", "quarto" }`, `cmd = { "IronRepl", "IronPythonSelect" }`, key `<leader>rP`.
- Python backend selection:
  - `auto`: uv project (`uv.lock` upward from cwd → `uv run --project <dir> --with ipython ipython --pylab=qt --no-autoindent`) > ipython > `python3 -i`.
  - Also selectable: `uv`, `ipython`, `python`.
  - `:IronPythonSelect [name]` and `<leader>rP`. After switching, offer a restart via `vim.ui.select`.
- REPL definitions:
  - `sh` → `zsh` (Windows `powershell`). Fix the old `has("win64")` truthiness bug, see DEVIATIONS.
  - python with `bracketed_paste_python`.
  - `r` → `R`.
- Iron settings: `repl_open_cmd = view.split.vertical("40%", { winfixwidth=false, winfixheight=false, number=true })`,
  `scratch_repl`, `highlight = { italic = true }`, `ignore_blank_lines`,
  iron keymaps `send_motion = "<leader>rm"`, `send_code_block = "<leader>rB"`.
- Buffer-local keys on FileType python/quarto under `<leader>r`:

  | Key | Action |
  |---|---|
  | `R`, `T` | IronRepl |
  | `r` | IronRestart |
  | `i` | IronFocus |
  | `H` | IronHide |
  | `F` | send_file |
  | `f` | `%run "<file>"` |
  | `l`, `s` | send line (n) / visual_send (v) |
  | `xf` | send function (motion `af`) |
  | `w` | send word |
  | `<CR>` | send CR |
  | `p`, `b` | send paragraph |
  | `I` | interrupt (`\x03`) |
  | `K` | close_repl (fix: call the function, see DEVIATIONS) |
  | `L` | clear (`\x0c`) |
  | `u`, `C`, `xu`, `xc` | send until cursor |
  | `c` | reset (`%reset -f` / `rm(list=ls())`) |
  | `q` | quit |
  | `Q` | debug quit |
  | `v` | visidata float (n, v) |
  | `Vs` / `Vh` | visidata vertical / horizontal |
  | `oh`/`h`, `ot`/`t` | df head / tail (n, v) |
  | `oT` | type |
  | `od` | shape |
  | `oc` | columns |
  | `oS` | describe |
  | `ov` | view |

  which-key groups: `<leader>r` REPL, `rV` Visidata, `ro` Object Browser, `rx` Execute.
- visidata: write the variable to `dir_vd_temp/<var>.parquet` via the REPL (chainladder Triangle
  aware), then open `vd <file>` in `Snacks.terminal` (float / vsplit / split). This replaces toggleterm `TermExec`.
- All helper functions become `M.*` in `lua/kraxli/iron.lua`; no globals.

**sidekick.nvim** (from the `ai.sidekick` extra + `sidekick.lua` + `sidekickX.lua`).
- Opts:
  - `nes.enabled = false` (with the old diff/signs/jumplist settings). This also keeps LazyVim
    from enabling the copilot LSP.
  - `cli.watch = true`, `cli.mux.enabled = true`
  - `cli.win.keys = { stopinsert = false, hide_ctrl_q = { "<c-q>", "hide", mode = "nt", desc = "hide the terminal window" } }`
  - tools: `claude`, `gemini`, `antigravity` and `agy` (cmd `agy`, `is_proc`, resume/continue
    `--continue`, `format` escaping), and `copilot` (`copilot --banner --allow-tool write`)
- Keys: override the LazyVim extra's keys.

  | Key | Action |
  |---|---|
  | `<leader>a<CR>`, `<leader>aA` | toggle installed CLI |
  | `<leader>aa` | Antigravity (**overrides** LazyVim "toggle CLI") |
  | `<leader>aC` | Claude |
  | `<leader>ac` | Copilot CLI |
  | `<leader>ag` | Gemini |
  | `<leader>aO` | OpenCode |
  | `<leader>as` | select (`filter = { installed = true }`; fix the old typo `intalled`) |
  | `<leader>ad` | detach |
  | `<leader>at` | send `{this}` (n, x) |
  | `<leader>af` | send `{file}` |
  | `<leader>av` | send `{selection}` (x) |
  | `<leader>ap` | prompt (n, x) |
  | `<leader>al` | toggle copilot LSP (`vim.lsp.enable("copilot", not vim.lsp.is_enabled("copilot"))` + notify) |
  | `<leader>aP` | snacks file picker over `PLAN.md` / `PLAN.*.md` (rg, ignored=true, auto_confirm) |
  | `<C-.>` (n, x, t, i) | **toggle** installed CLI (LazyVim's is "focus") |
  | `<tab>` (n) | disabled here, handled by the oil `<Tab>` key |

- Keep LazyVim's `<leader>uN` (NES toggle) and the snacks picker `<a-a>` sidekick_send action.
- Mason: ensure `copilot-language-server`.

**Terminal & command-line keymaps:** see "Keymaps" above.

### Other plugins to add or configure (missing in LazyVim or differently configured)

| Plugin | Spec notes |
|---|---|
| `zbirenbaum/copilot.lua` (ai.copilot extra) | `suggestion = { enabled = true, auto_trigger = true, hide_during_completion = true, debounce = 15, trigger_on_accept = true, keymap = { accept = false, accept_word = "<M-w>", accept_line = "<M-l>", next = "<M-]>", prev = "<M-[>", dismiss = "<C-]>" } }`, `panel.enabled = false`. blink keys (via `opts = function`): `<M-Down>` next, `<M-Up>` prev, `<M-w>` accept_word, `<M-j>` accept_line→select_next→fallback, `<M-k>` dismiss→select_prev→fallback, `<M-c>` dismiss, `<M-a>` toggle_auto_trigger. `<Tab>` accept is already handled by LazyVim's `ai_accept`. |
| `saghen/blink.cmp` | insert `<C-k>`/`<C-j>` select_prev/next (fallback); `completion.ghost_text.enabled = true`; `signature.enabled = true`; `sources.providers.path.opts = { trailing_slash = false, show_hidden_files_by_default = true }`; cmdline as above. Extra sources: `moyiz/blink-emoji.nvim` (default, score -1), `kdheepak/cmp-latex-symbols` via `saghen/blink.compat` (default, score -1), `jmbuhr/cmp-pandoc-references` (`cmp-pandoc-references.blink`, score 10), `Kaiser-Yang/blink-cmp-git` + `disrupted/blink-cmp-conventional-commits` per_filetype `gitcommit, octo, NeogitCommitMessage` (check lang.git first; don't duplicate a git source). Skip the `avante_*` providers (avante is only in `avanteX.lua_`, so it was never loaded). On Windows: `fuzzy.implementation = "lua"`, curl `-k --insecure --ssl-no-revoke`. |
| `nvim-mini/mini.snippets` (extra) | add loaders `gen_loader.from_lang()`, `.vscode/project.code-snippets`, `.vscode/<lang>.code-snippets`; `snippets/global.json` only if the file exists (it does not in the reference); empty `mappings` (blink handles jumps); neogen `snippet_engine = "mini"`. |
| `nvim-mini/mini.surround` (extra) | mappings **`sa`, `sd`, `sr`, `sf`, `sF`, `sh`, `sn`** (old vim-sandwich muscle memory) instead of `gs*`. Do NOT add vim-sandwich. |
| `folke/flash.nvim` (LazyVim) | free `s`/`S`: `{ "s", mode = {"n","x","o"}, false }`, `{ "S", mode = {"n","x","o"}, false }`; jump on **`gs`**, treesitter on **`gS`** (n, x, o). Keep `r`/`R`/`<c-s>` cmdline toggle. |
| `nvim-mini/mini.move` (extra) | mappings `<M-S-Left/Right/Down/Up>` for both selection and line (n, v). |
| `mrjones2014/smart-splits.nvim` | `build = "./kitty/install-kittens.bash"`, `opts = { at_edge = "stop" }`; keys `<C-h/j/k/l>` move, `<C-arrows>` resize 2. |
| `R-nvim/R.nvim` (lang.r) | replace opts with the old `config`: `R_path="/usr/bin"` (Windows path variant), `R_args={"--quiet"}`, `min_editor_width=72`, `rconsole_width=78`, `pipe_version="magrittr"`, `nvimpager="split_v"`, `view_df` (parquet save_fun + visidata open_app via Snacks.terminal), `objbr_mappings` (incl. `view_object_details`), `rm_knit_cache`, `synctex`, `auto_start="always"`, `objbr_auto_start=false`, `hook.on_filetype` with the `<leader>r*` keys from r-nvimX.lua. Insert maps kept: `<m-->`, `aa`, `ää`, `__`, `..` → RInsertAssign; `<<`, `,,`, `<m-.>`, `<m-,>` → RInsertPipe. `<C-Enter>`/`<S-Enter>` send line/selection (n, v, i). The FileType autocmds `auto_ft_r`, `auto_rmd_qmd`, `auto_ft_rnoweb` (knit `<leader>rk*`, chunks, goto) and `RSetWd` command + which-key groups. **Drop** the bare-key duplicates that shadow core motions (`fa`, `fc`, `fd`, `pp`, `pd`, `aa`/`ao` in normal mode, `m`, `r<Left>`, `r<Right>`) and the insert-mode `r<left>` / `<leader>rx<left>` maps; their `<leader>r…` equivalents stay (add `<leader>rxa` = RSendAllFun). See DEVIATIONS. LazyVim's `<Enter>` RDSendLine hook is replaced by the old hook. |
| `mfussenegger/nvim-dap` (dap.core) | F-keys: `<F5>` continue, `<F6>` pause, `<F7>`/`<S-F5>` terminate, `<C-F5>` restart_frame, `<F8>` toggle breakpoint, `<F9>` conditional breakpoint (vim.ui.input), `<F10>` step over, `<F11>` step into, `<F12>` step out. R adapter (`vscDebugger::.vsc.listenForDAP()`, port 18721) + `dap.configurations.r`. `theHamsta/nvim-dap-virtual-text` is already in dap.core. |
| `quarto-dev/quarto-nvim` + `jmbuhr/otter.nvim` | `ft = { "quarto" }`, `cmd = "QuartoPreview"`; `lspFeatures` (languages python, julia, bash, html; diagnostics on BufWritePost; completion), `codeRunner = { enabled = true, default_method = "iron", never_run = { "yaml" } }`; `vim.env.QUARTO_PYTHON = vim.fn.exepath("python")`. Buffer keys on FileType quarto + markdown: `<leader>qp/qc/qu/qa/qh/qd`, `<leader>rc` send cell, `ra` above, `rb` below, `rA` all, `rl`/`rs` line, x `rs` range, `rE` run all languages (fixed). which-key group `<leader>q` Quarto. |
| `GCBallesteros/jupytext.nvim` | python and r → `qmd`/quarto style, `force_ft = "quarto"`. |
| `benomahony/uv.nvim` | port uv-nvimX.lua fully (start_dir, default packages list, `UVInit`, `UVAddDefaults`, `UVDeleteProject`, keys `<leader>vi/vM/vD/vu`, uv.nvim `keymaps.prefix = "<leader>v"`, `commands=false`, `init=false`). |
| `linux-cultist/venv-selector.nvim` (lang.python) | old opts (`name = { "env", ".env", "venv", ".venv" }`, `parents=0`, MAMBA paths) only where compatible with the installed version; key `<leader>vv`. |
| `stevearc/overseer.nvim` (extra) | remove `<leader>o*` keys, add `<leader>m*`; task_list bindings (`<C-hjkl>`=false, `q` close, `K`/`J` detail, `<C-p>`/`<C-n>` scroll); templates "compile with compiler", "view file output", "present with pdfpc", "g++ build", "run script" and commands `OverseerWatchRun`, `AutoCompile`, `Compile`, `ViewOut`, `ViewOutAuto`, `Present`. Old `strategy = "toggleterm"` → overseer default (toggleterm is not installed). Check the installed overseer API (`run_task` vs `run_template`) before porting. |
| `nvim-neotest/neotest` (test.core) | keys moved to `<leader>T` (see table); remove LazyVim `<leader>t*`; neotest-python comes from lang.python; skip neotest-scala. Keep the virtual_text newline-stripping `vim.diagnostic.config` for the neotest namespace. |
| `ThePrimeagen/refactoring.nvim` (extra) | remap every key from `<leader>r…` to `<leader>R…`. |
| `NeogitOrg/neogit` | `disable_builtin_notifications`, `disable_signs`, status `<S-Tab>` = Close, `integrations = { snacks = true, codediff = true }`, `diff_viewer = "codediff"`; keys `<leader>gG`, `<leader>gn` (commit), global `<S-Tab>`. |
| `esmuellert/codediff.nvim` | port opts (tree explorer, `]C/[C` hunks, `]D/[D` files, `<leader>D*` conflict keys) and the `<leader>D` keys (`get_default_branch` via `vim.system`). |
| `MagicDuck/grug-far.nvim` (LazyVim) | `windowCreationCommand = "split"`, `transient = true`, instance `main`; keys per prefix table; neo-tree `S` = grug_far_replace command; oil `S`. |
| `stevearc/quicker.nvim` | `event = "VeryLazy"`, `>`/`<` expand/collapse context; `<leader>xq`/`<leader>xl` toggles (override LazyVim's). |
| `kevinhwang91/nvim-bqf` | `ft = "qf"`, `preview.auto_preview = false`, `func_map = { split = "-", vsplit = "|" }`. |
| `lewis6991/gitsigns.nvim` | `signcolumn = false`, `numhl = true`, `current_line_blame_opts.ignore_whitespace = true`. |
| `nvim-neo-tree/neo-tree.nvim` (extra) | `filtered_items.always_show = { ".github", ".gitignore" }`, window mappings `\`=open_split, `\|`=open_vsplit, `s`=noop, `S`=grug_far_replace, the `nesting_rules` (docker, git_files, readme, tex, tool_versions), `hijack_netrw_behavior = "disabled"`; `<leader>E` toggle-focus (see prefix table). |
| `folke/snacks.nvim` | `dashboard.enabled = true`, `indent.enabled = false`, `notifier = { timeout = 1000, top_down = false }`, picker preview `wo` (no number/relativenumber/signcolumn/foldcolumn), `terminal.win.keys.term_normal = false`, `words` keys `]]`/`[[` also in `t` mode, `<leader>i` image hover, `<leader>f*` extras from the prefix table. Skip the mehalter gitbrowse URL patterns. |
| `catppuccin/nvim` | LazyVim `colorscheme = "catppuccin-macchiato"`; opts `dim_inactive = { enabled = true, percentage = 0.25 }`, `float = { solid = true, transparent = false }`, `default_integrations = false`, `auto_integrations = true`, `native_lsp.inlay_hints.background = false`, the `custom_highlights` list. Highlights `CursorLineFold`→`CursorLineNr`, `GitSignsCurrentLineBlame` italic NonText fg. |
| `nvim-mini/mini.icons` (LazyVim) | add the old `file`/`filetype` icon overrides and `lsp.copilot` glyph. |
| `HiPhish/rainbow-delimiters.nvim` | `event = "LazyFile"`, `main = "rainbow-delimiters.setup"`, condition skips big files; `<leader>u(` toggle. |
| `andymass/vim-matchup` | `event = "LazyFile"`; `vim.g.matchup_matchparen_nomode = "i"`, `matchup_matchparen_deferred = 1`, `matchup_matchparen_offscreen = {}`. |
| `junegunn/vim-easy-align` | `ga` (n, x) → `<Plug>(EasyAlign)`. |
| `MeanderingProgrammer/render-markdown.nvim` (lang.markdown) | `completions.lsp.enabled = true`, `pipe_table.enabled = false`, `sign.enabled = false`, `checkbox.enabled = false`, `heading = { sign = false, icons = {} }`, `file_types` add `quarto`. |
| `iamcco/markdown-preview.nvim` (lang.markdown) | `vim.g.mkdp_auto_close = 0`; ft add quarto; buffer commands `PreviewStart`, `Pv`, `PreviewClose`, `Pc` (not `PreviewPick`, see User commands); buffer key `<leader>V` toggle (`<leader>cp` already from LazyVim). |
| `dkarter/bullets.vim` | ft markdown/plaintex/text/tex; port the `g:bullets_*` settings and `g:bullets_custom_mappings` list (which is ft-aware); add `gD` demote / `gP` promote **to that list**; drop the raw global `nmap o/O/gN/gD/gP` block (bug, see DEVIATIONS). `<leader>zt` (n) → `kraxli.utils.handle_checkbox_bullets()`, (v) → `handle_checkbox_range()`. |
| `renerocksai/telekasten.nvim` + `nvim-telekasten/calendar-vim` + `nvim-telescope/telescope.nvim` (as a plain dependency, not the LazyVim picker extra) | port opts (home = `vim.g.dirPkd` when `user.settings` loaded, else "."), `calendar_keys`, `Tk` command, `<leader>z*` keys (`#`, `b`, `c`, `C`, `f#`, `fd`, `ff`, `fF`, `fg`, `fw`, `i`, `I`, `J`, `l`, `n`, `N`, `m`, `p`, `r`, `T`, `W`, `y`, `z`, `x`), `<c-space>` toggle todo (n, v), insert `]]` insert link, `<leader>zB` backlinks (→ `kraxli.utils.show_backlinks`, now implemented). Not ported: telekasten's `<leader>zt` (owned by bullets). Fix the old `local.settings` check to `user.settings`. |
| `xheisenbugx/org.nvim` | `main = "org"`, ft org, opts from org-nvimX.lua (org_directory = `vim.g.dirPkd.."/org"`, agenda/capture/ui/mappings prefix `<leader>o`), `:OrgActions` + `<leader>oo`, org-list autocmd. |
| `okuuva/auto-save.nvim` | port opts (immediate_save BufLeave/FocusLost, defer_save InsertLeave/TextChanged, cancel on InsertEnter, condition: only buffers with a filetype and empty buftype, debounce 1000); `cmd = "ASToggle"`. |
| `preservim/vim-pencil` + prose mode | commands `ProseMode`, `ProseModeOff`, `ProseModeToggle`; buffer maps `z+` (`[s1z=`), `ia` `--`→`–`, `---`→`—`; capitalisation autocmd. |
| `tpope/vim-abolish` | ft markdown/text/vimwiki/R/r/tex with the old `Abolish` corrections list. |
| `HakonHarnes/img-clip.nvim` | ft markdown/quarto/latex, `prompt_for_file_name = false`, drag_and_drop insert_mode; `<leader>P` paste. |
| `Zeioth/markmap.nvim`, `ellisonleao/glow.nvim`, `dhruvasagar/vim-table-mode` | as in writingX.lua (vim-table-mode keeps its explicit `enabled = true`). |
| `OXY2DEV/helpview.nvim` | `ft = "help"`, `preview.icon_provider = "mini"`. |
| `mikesmithgh/kitty-scrollback.nvim` | as in reference (`event = "User KittyScrollbackLaunch"`). |
| `nextflow-io/vim-language-nextflow` | `ft = "nextflow"`. |
| `vuki656/package-info.nvim` | `event = "BufRead package.json"`, `hide_up_to_date = true`. |
| `folke/trouble.nvim` (LazyVim) | `keys = { ["<Esc>"] = "close", ["<C-E>"] = "cancel" }`; keymaps already match LazyVim. |
| `folke/which-key.nvim` (LazyVim) | `plugins.spelling.enabled = false` (z= uses snacks). Register groups for the prefix table. |
| `Joakker/lua-json5` | `enabled = require("kraxli.os").is_unix` (old: `has("unix") == 1`), `build = is_win and "powershell ./install.ps1" or "./install.sh"` (kept verbatim even though Windows is disabled), `lazy = true`. |

### Not ported (and why)

These are handled by a LazyVim plugin, or are disabled, broken or irrelevant in the reference:

| Not ported | Reason |
|---|---|
| AstroNvim core (astrocore, astroui, astrolsp), heirline (+ clock/breadcrumbs) | LazyVim + lualine (lualine already shows the clock). |
| `aerial.nvim` | `editor.outline` extra (`<leader>cs`). |
| `vim-sandwich` | mini.surround with `s*` mappings. |
| `mini-files` | oil. |
| `codesettings.nvim` | `lsp.neoconf` reads `.vscode/settings.json`. |
| `SchemaStore` spec | `lang.json` / `lang.yaml`. |
| `nvim-notify` | snacks notifier. |
| `better-escape.nvim` | the old config disabled its insert mappings; the `jj`/`jk` maps replace it. |
| **Disabled in the reference** | `vim-slime` + `vim-slime-cells` (`slimeX.lua`), `codecompanion.nvim`, `neorg` (`norgX.lua`), `vim-wakatime`, `neo-img`, `noice.nvim`, `none-ls` + `mason-null-ls` (`disabled.lua`, `writingX.lua`), `LuaSnip`, `org-bullets.nvim`, `nvim-metals` (its `enabled` function is false: no `cs`/`coursier`) |
| **Not in a loaded `.lua` file** | `avanteX.lua_` (avante), `codeium.lua_`, `copilot-chat.lua_`, `minuetX.lua_`, `orgmode-nvimX.luaX` (nvim-orgmode), `community.lua` (astrocommunity `pack.markdown`, `markdown-and-latex.vimtex`; not imported). The LazyVim extras `lang.markdown`/`lang.tex` stay, because they are the user's own LazyVim choice. |
| `clangd_extensions`, `nvim-vtsls`, `sqls.nvim`, mason-nvim-dap js handlers, `mason` AstroNvim registry | not installed here / Micah's language setups. |
| `vscode.lua` | LazyVim has its own `vscode` extra if ever needed. |
| `cache-colorscheme` | overridden by `catppuccin-macchiato` in the old init.lua. |

## Enable flags and OS-specific behaviour

### `enabled` flags

- Every **ported** spec keeps the `enabled` value it had in the reference: `true`, `false` or a
  condition (`cond` likewise). Write it explicitly in the new spec, even when `true` is the default.
  A spec that had no `enabled` gets none.
- Ported plugins with an explicit flag:
  - `dhruvasagar/vim-table-mode`: `enabled = true`
  - `Joakker/lua-json5`: `enabled = kos.is_unix`
- **Feature-level** `enabled` flags inside `opts` are part of the port and stay exactly as they were:

  | Plugin | Flags |
  |---|---|
  | copilot.lua | `panel.enabled = false`, `suggestion.enabled = true`, `nes.enabled = false` |
  | sidekick | `nes.enabled = false`, `cli.mux.enabled = true` |
  | snacks | `dashboard.enabled = true` (snacksX overrides snacks.lua's false), `indent.enabled = false` |
  | render-markdown | `pipe_table.enabled = false`, `sign.enabled = false`, `checkbox.enabled = false`, `completions.lsp.enabled = true` |
  | which-key | `plugins.spelling.enabled = false` |
  | auto-save | `enabled = true` |
  | quarto | `lspFeatures.enabled = true`, `diagnostics.enabled = true`, `completion.enabled = true`, `codeRunner.enabled = true` |
  | blink | `cmdline.enabled = true`, `signature.enabled = true`, `ghost_text.enabled = true` (insert and cmdline) |
  | conform (via `vim.g.autoformat`) | format-on-save off |
  | LSP | `codelens = false`, inlay hints on (with the insert-mode autocmd) |

- Plugins disabled in the reference are **not** ported (see "Not ported"). The LazyVim-side
  `enabled = false` overrides this plan introduces (noice, LazyVim plugins replaced by old ones) are
  listed in DEVIATIONS.

### `lua/kraxli/os.lua`

```lua
local M = {}
M.is_win  = vim.fn.has("win32") == 1 or vim.fn.has("win64") == 1
M.is_mac  = vim.fn.has("mac") == 1 or vim.fn.has("macunix") == 1
M.is_unix = not M.is_win and vim.fn.has("unix") == 1   -- true on Linux and macOS, as before
return M
```

- **All** OS checks in the new config go through this module (`local kos = require("kraxli.os")`).
  Never use bare `vim.fn.has(...)` in a boolean context: it returns 0/1, and `0` is truthy in Lua.
  That bug appears several times in the reference (see the table).
- The old code used `has("win64")` for Windows. `win32` is also set on 64-bit Windows, so `is_win`
  covers both.

### OS-specific branches to port (all of them, both branches)

| Where (new file) | Old source | Windows / other branch | Unix branch |
|---|---|---|---|
| `lua/config/options.lua` | init.lua | PowerShell `shell`, `shellcmdflag`, `shellredir`, `shellpipe`, `shellquote`, `shellxquote` | defaults |
| `lua/config/options.lua` | raw.lua | `python3_host_prog = "C:/ProgramData/Anaconda3-5.2.0/python.exe"` | `/usr/bin/python3` (`python_host_prog = /usr/bin/python` too) |
| `blink.lua` | blinkX.lua | `fuzzy.implementation = "lua"`, `prebuilt_binaries.extra_curl_args = { "-k", "--insecure", "--ssl-no-revoke" }` | `"prefer_rust"`, no extra args |
| `dap.lua` | dapX.lua | R adapter `R.exe` | `R` |
| `iron.lua` / `kraxli/iron.lua` | iron-nvimX.lua | python exe `python`; R REPL `R.exe`; sh REPL `powershell`; visidata `vd.exe`; `visidata()` sends the chainladder snippet with a trailing `"; \r "` | `python3` (fallback `python`); `R`; `zsh`; `vd`; plain send. **Fix:** the old sh check `if vim.fn.has "win64" then` was always true, so powershell ran on Linux too. The old `newlines` local was unused, so it isn't ported |
| `r.lua` | r-nvimX.lua | `R_path = "C:\\Program Files\\R\\R-4.4.2\\bin\\x64"`, `graphical_device = "windows"`, `pdfviewer = "mupdf"`; `vd.exe` in `csv_app` | `/usr/bin`, `"X11"`, default viewer; `vd` |
| `lua/config/autocmds.lua` (`kraxli_vd_cache`) | autocmdsX.lua | `Remove-Item -Path "<dir>*.*" -recurse -Force` | `rm -rf <dir>*`. **Fix:** old `if vim.fn.has "unix" then` was always true |
| `org.lua` | org-nvimX.lua | `agenda_files = { dirPkd .. "/org/**" }` | `{ dirPkd .. "/**/*" }`. **Fix:** old `has "unix" and …` was always true |
| `overseer.lua` | overseer.lua | `python.exe`, `Rscript.exe` in the templates | `python`, `Rscript`. **Fix:** in "compile with compiler" (Rscript) and "view file output" (python, Rscript) the old `has('unix') and … or ….exe` was always true; the `== 1` checks in "compile with compiler" (python) and "run script" were already correct |
| `json5.lua` | json5X.lua | disabled; `build = "powershell ./install.ps1"` | enabled; `./install.sh` |
| `kraxli/utils.lua` | utils.lua | `getOs()` → `"win"` / `"powershell"` (when `shell == powershell`); `execute`/`sys_app_open` Windows branch (`silent! !explorer`/`Start-Process` + `shellescape`) as fallback after `vim.ui.open`; `cacheClean` Windows dirs (`nvim-data`) and no `-rf` | `"unix"` / `"mac"`; `vim.ui.open` (xdg-open / open); `rm -rf`. **Fix:** `getOs` `has "win64" or has "win32"` was always true; `cacheClean` used nonexistent `vim.has` |

**Not ported** (inactive anyway):
- `community.lua` `win_plugins` (copilot variants for Windows): the file wasn't imported and the entries were commented out.
- The julials `JULIA_DEPOT_PATH` separator logic: julials isn't ported.
- `vscode.lua` (`if not vim.g.vscode`).

On Linux every fix above leaves behaviour unchanged, except the iron `sh` REPL, which now really
starts `zsh` instead of `powershell`.

## Helper functions (port ALL of them)

Every helper from the old config is ported, whether or not a mapping currently calls it. That covers
kraxli's own helpers and the AstroNvim helper APIs the old config relied on. Rules:

- **No globals.** The old code leaked `selection`, `path`, `sys_app`, `bullet`, `home`, `R_path`,
  `file_path_gtd_actions` and the iron functions into `_G`. Use locals and module fields.
  - Exception: `user.settings` keeps its globals (`dirGdrive`, `dirPkd`, …) and `dir_vd_temp`. Other
    code reads them; leave them as they are.
- **Keep names and signatures** (`require("utils").x()` → `require("kraxli.utils").x()`), so ported
  mappings, commands and the user's habits keep working.
- **Fix real bugs**, but don't redesign. Each fix goes in DEVIATIONS §4.
- Annotate each module with LuaCATS (`---@param` / `---@return`) and keep the old fold markers / section comments.
- Unit-check headlessly: `nvim --headless -c 'lua local u=require("kraxli.utils"); print(vim.inspect(vim.tbl_keys(u)))' -c q`
  must list every function below.

### `lua/kraxli/utils.lua` (from reference `lua/utils.lua`)

**Kept as is:**

| Function | Notes |
|---|---|
| `M.CREATE_UNDO`, `create_undo()` | |
| `copy_relative_path()`, `copy_absolute_path()`, `copy_dir(quotes)` | |
| `pandoc2(file_ext)` | `:!pandoc % -o "%:p:r_<timestamp>.<ext>"` |
| `vim_opt_toggle(opt, on, off, name)` | |
| `async_run(cmd, on_finish)` | jobstart → quickfix with `efm` |
| `toggle_qf()` | |
| `rm_trailing_spaces(str)` | |
| `reset_cursor_pos(callback, offset, ...)` | |
| `handle_checkbox_line(line_num)`, `handle_checkbox_bullets()`, `handle_checkbox_range()` | `goto` is fine in LuaJIT |
| `select_checkbox()` + the `checkboxes` table | currently unmapped; keep unmapped |
| `getOs()` (local) | fix: `has(...) == 1`; the old `or` chain was always truthy |
| `remove_empty_lines(lines)`, `is_whitespace(str)` (locals) | |

**Changed:**

| Function | Change |
|---|---|
| `show_absolute_path()` | **missing in the old utils** although `:ShowPathAbs` called it. Implement: notify the absolute path, without copying it |
| `show_backlinks()` | **missing in the old utils** although telekasten `<leader>zB` called it. Implement as `require("telekasten").show_backlinks()` |
| `quick_notification(msg, type)` | `astronvim.notify` → `vim.notify(msg, level, { timeout = 0 })`. Map string types (`"info"`, `"error"`) to `vim.log.levels` |
| `better_search(key)` | `astronvim.utils.notify` → `vim.notify(..., ERROR)` |
| `create_toggle_term(args, count)` | reimplement on `kraxli.term` (Snacks.terminal). `args.cmd`, `args.direction` (`vertical`→right split, `horizontal`→bottom, `float`), `args.size`, `count` = terminal id. Toggle if it exists, else create |
| `visual_send_by_paste_to_ipython()` | yank to `+`, send `%paste` to terminal 99 (python), else send the visual lines, via `kraxli.term.send` |
| `send_visual_lines_to_ipython()`, `send_visual_lines_to_ipython_v2()` | same logic (indent trimming, `%autoindent` wrapping, empty-line removal); toggleterm `exec` → `kraxli.term.send(text, count)`; count = buffer number as before |
| `get_visual_selection()` | make `selection` local. Still yanks via register `v` with `noau normal! "vy` (document: clobbers `"v`) |
| `get_visual_range()`, `get_visual_lines()` | replace the no-op `vim.cmd [[normal :esc<CR> gv]]`: if currently in a visual mode, leave it with `vim.cmd("normal! \27")` so `'<`/`'>` update; otherwise use the last marks. `get_visual_range`: apply `col_end` to the last line (the old code lost it inside a comment) and handle single-line selections; trim leading/trailing whitespace as before |
| `execute(str)` | open with `vim.ui.open(str)` (cross-platform; replaces the global `sys_app` + `xdg-open`/`open`/`explorer`/`Start-Process` table). Keep the Windows/PowerShell branch only if `vim.ui.open` fails |
| `google()` | unchanged, via `execute` |
| `sys_app_open(mode)` | locals instead of globals. Visual modes (`v`, `V`, `\22`) → `get_visual_selection()`; otherwise `<cfile>` made absolute. If it is neither an existing path nor a URL → the current file's directory. Open with `vim.ui.open` |
| `openExplorer()` | broken before (undefined `osKey`, `<sfile>`). Open the current file's directory with `vim.ui.open(vim.fn.expand("%:p:h"))` |
| `cacheClean()` | broken (`vim.has` doesn't exist) and packer-era. Port as a **guarded** helper: `vim.fn.has`, drop the `packer_compiled.lua` line, use `stdpath("cache")` (+ Windows `nvim-data` dirs), and ask through `kraxli.confirm_popup.confirm` first. Never delete `stdpath("data")` without confirmation (it holds lazy plugins + mason). Not mapped |
| `insert_list_bullet(bullet_type)` | broken before (`luaeval('bullet')` reads a global that doesn't exist). Insert `<bullet> ` at the first non-blank with `nvim_buf_set_text`, keeping the old cursor shift (+2). Used by `<leader>zb` |

**Fixed as a side effect:** `remove_empty_lines` kept whitespace-only lines because of an
`or` logic error. Fix it to drop lines matching `^%s*$`.

### `lua/kraxli/term.lua` (new; replaces toggleterm, which isn't installed in LazyVim)

| Function | Behaviour |
|---|---|
| `open(cmd, opts)` | `Snacks.terminal.open(cmd, opts)`. `opts.direction`: `float`/`vertical`/`horizontal` → `win.position = float/right/bottom`; `opts.size` → `win.width`/`win.height`; `opts.count` → snacks `count` (terminal id) |
| `toggle(cmd, opts)` | same, via `Snacks.terminal.toggle` |
| `get(cmd, opts)` | `Snacks.terminal.get(cmd, vim.tbl_extend("force", opts, { create = false }))` |
| `send(text, count)` | find the terminal with that count (or the last used one) and `vim.api.nvim_chan_send(vim.bo[buf].channel, text)`. Append `\r` if missing |

Used by `utils.create_toggle_term` / `send_*`, iron's visidata, R.nvim's `view_df.open_app` /
`set_csv_app`, `<leader>tP`, `<leader>tf/th/tv`, and the R/visidata `TermExec name=visidataTerm`
replacements. Use a fixed count or id for visidata, so repeated calls reuse one terminal.

### `lua/kraxli/astro.lua` (AstroNvim helper compat layer)

Reimplement exactly the AstroNvim APIs the old config called, with the same names and argument order.
Ported plugin specs can then stay close to the reference.

| Old AstroNvim API | Used in (old) | Implementation |
|---|---|---|
| `astrocore.buffer.nav(n)` | `L`/`H`, `]b`/`[b`, `<C-PageDown/Up>` | `require("bufferline").cycle(n)` |
| `astrocore.buffer.move(n)` | `<leader>br`/`<leader>bl` | `require("bufferline").move(n)` |
| `astrocore.buffer.close(bufnr, force)` | `q` autocmd | `Snacks.bufdelete({ buf = bufnr or 0, force = force })` (prompts via `vim.fn.confirm`, i.e. confirm_popup) |
| `astrocore.buffer.close_left()` / `close_right()` | `<leader>bL`/`<leader>bR` | `vim.cmd.BufferLineCloseLeft()` / `BufferLineCloseRight()` |
| `astrocore.buffer.wipe(bufnr, force)` | oil `OilActionsPost` | `Snacks.bufdelete({ buf = bufnr, force = force, wipe = true })` |
| `astrocore.buffer.is_valid(bufnr)` | conform, grug-far, rainbow, prose mode | `nvim_buf_is_valid(b) and vim.bo[b].buflisted` (bufnr defaults to 0) |
| `astrocore.buffer.has_filetype(bufnr)` | conform | `vim.bo[bufnr].filetype ~= ""` |
| `astrocore.buffer.is_large(bufnr)` | rainbow-delimiters | `vim.bo[bufnr].filetype == "bigfile" or vim.b[bufnr].bigfile == true` (LazyVim/snacks bigfile) |
| `astrocore.toggle_term_cmd(opts)` | `<leader>tP` | `kraxli.term.toggle(opts.cmd, opts)` |
| `astrocore.cmd(cmd, show_error)` | oil git status, codediff | `vim.system(cmd, { text = true }):wait()` → stdout on code 0, else nil (notify if `show_error`) |
| `astrocore.patch_func(orig, override)` | oil refresh, codesettings, julials | `return function(...) return override(orig or function() end, ...) end` |
| `astrocore.extend_tbl(default, opts)` | many specs | `vim.tbl_deep_extend("force", default or {}, opts or {})` |
| `astrocore.list_insert_unique(dst, src)` | treesitter/mason lists, render-markdown | append items of `src` not yet in `dst`; return `dst` |
| `astrocore.with_file(path, mode, fn)` | cache-colorscheme | `io.open` + `pcall(fn, file)` + close |
| `astrocore.set_mappings(map_tbl, base)` | prose mode, texlab | iterate `{ mode = { lhs = rhs_or_spec } }`; spec `[1]` = rhs; `false` deletes; pass `desc`/`expr`/`silent`/`buffer` from spec + `base` to `vim.keymap.set`; mode `ia` → `vim.cmd.iabbrev` (buffer-local with `<buffer>` when `base.buffer`) |
| `astrocore.on_load(plugins, fn)` | dap-virtual-text | `LazyVim.on_load` (string or list) |
| `astrocore.is_available(name)` | trouble/todo | `LazyVim.has(name)` |
| `astrocore.notify(msg, level, opts)` | conform toggles, rainbow, sidekick | `vim.notify(msg, level, vim.tbl_extend("keep", opts or {}, { title = "Neovim" }))` |
| `astroui.get_icon(name, padding)` | oil columns, trouble, bqf sign | lookup table for the names used: `DefaultFile`, `FolderClosed`, `FolderOpen`, `FoldOpened`, `FoldClosed`, `Selected`, `Clock`; take glyphs from `LazyVim.config.icons` where they exist, else the AstroNvim glyphs; apply right padding |
| `astroui.get_hlgroup(name)` | highlight overrides | `vim.api.nvim_get_hl(0, { name = name, link = false })`, returning `fg`/`bg` as `#rrggbb` strings (like `Snacks.util.color`) |

**Not ported:**
- The `astroui.status.*` / heirline component API (statusline, winbar, buffer_picker): replaced by lualine.
- `astrocore.buffer` functions that nothing called.

Prefer direct LazyVim/Snacks calls in **new** code. The compat layer is only there so ported code keeps its shape.

### `lua/kraxli/confirm_popup.lua`

- Copy it verbatim: `M.confirm(msg, choices, default, type)`, `M.quit_all()`, `M.setup()`, and the
  locals `parse_choices` and `titles`.
- Call `require("kraxli.confirm_popup").setup()` from `lua/config/keymaps.lua` (VeryLazy) with `pcall`.
  This overrides `vim.fn.confirm`, so `Snacks.bufdelete` ("Save changes to …?") and other Lua callers
  get the popup, as AstroNvim's buffer close did.
- `<leader>Q` → `quit_all()`.

### `lua/kraxli/vimfuncs.lua` (Vimscript from `raw.lua`)

- Keep `Header_promote(...)`, `Header_demote(...)` and `NumberedList(...) range` **verbatim** in one
  `vim.cmd [[ ... ]]` block. They use `v:count` and ranges, and the `:HeaderPromote`, `:HeaderDemote`
  and `<leader>zh/zH` callers expect the Vimscript names.
- `require` it before the commands and keymaps that call it.

### Local helpers inside plugin files (port inside the corresponding spec)

| Helper | From | Port note |
|---|---|---|
| `yaml_ft(path, bufnr)` | astrocore.lua | filetype function in `vim.filetype.add` |
| `grug_far_open(opts, selection)` | grug-far.lua | `astrocore.extend_tbl` → `vim.tbl_deep_extend` |
| `get_default_branch()` | codediff.lua | `vim.system({ "git", "rev-parse", "--verify", origin })` |
| oil `parse_output`, `git_status_index`, `new_git_status`, `perm_hlgroups`, column defs | oil.lua | see oil spec |
| `copilot_action(action)` | copilot-lua-cmpX.lua | blink keymap helper |
| `has_words_before()` | copilot-lua-cmpX.lua | unused in the old config; port next to `copilot_action` for completeness |
| `find_ipython`, `find_python`, `uv_command`, `ipython_command`, `python_command`, `py_command`, `py_repl_command`, `set_py_backend`, `select_py_backend`, `get_visual_selection`, `get_vriable_name` | iron-nvimX.lua | locals in `kraxli/iron.lua` (keep the `get_vriable_name` spelling or alias it) |
| `visidata`, `file_run`, `reset_clear`, `display_scope`, `df_columns`, `variable_str`, `view_var`, `df_head`, `df_tail`, `get_var_type`, `debug_quit`, `quit`, `object_summary`, `dim_shape` | iron-nvimX.lua (globals) | `M.*` in `kraxli/iron.lua`; visidata via `kraxli.term` |
| `keymap_modes(modes, command, keymap, opts)`, `set_csv_app(app, mode, args)` (global), `view_object_details()` | r-nvimX.lua | locals / `M.*` in the R spec; `set_csv_app` made local |
| `in_start_dir`, `uv_add_defaults_cmd`, `has_project`, `check_uv`, `default_modules`, `uv_init`, `delete_project` | uv-nvimX.lua | locals in the uv spec |
| `configure_prose_mode(new_state)` + `prose_keymaps` | prose_mode.lua | uses `astro.set_mappings` / `vim.keymap.del` |
| `list_content`, `exit_empty_item`, `is_task_line`, `is_headline`, `org_return` | org-nvimX.lua | inside the org FileType callback |
| `stop_all_sessions` | mini-snippets.lua | in the snippet-stop autocmd (if still needed) |
| `send_cell`, `nav_cell` | slime.lua | **not ported** (vim-slime disabled in the reference) |

## Tests

Test what can silently break: the ported helpers (they had real bugs), the AstroNvim compat layer,
and the conflict-resolution decisions in the keymap tables. Don't test plugin internals or visual
appearance. Write the unit tests **together with** each helper module. Run them before moving on.

### Harness

- `tests/harness.lua`: a ~60-line runner with no plugin dependency (plenary is only installed
  transitively, so don't rely on it).
  - `describe(name, fn)`, `it(name, fn)`, `before_each(fn)`
  - `eq(expected, actual, msg)` (deep compare with `vim.deep_equal`, prints `vim.inspect` diff), `ok(cond, msg)`
  - `stub(tbl, key, fn)`, restored automatically after each `it`
  - At the end: print a summary and `os.exit(failures == 0 and 0 or 1)`. Wrap every `it` in `pcall`
    so one failure doesn't stop the suite.
- `tests/run.sh`:
  ```sh
  set -e
  cd "$(dirname "$0")/.."
  for f in tests/unit/*_spec.lua; do
    nvim --headless -u NONE --cmd "set rtp^=$PWD" -c "luafile tests/harness.lua" -c "luafile $f" || exit 1
  done
  for f in tests/integration/*_spec.lua; do   # full config; needs plugins installed (Lazy! sync once)
    nvim --headless -c "luafile tests/harness.lua" -c "luafile $f" || exit 1
  done
  ```
- Tests must not touch the network, the real clipboard, or real files outside a `vim.fn.tempname()` dir.
  - Stub `vim.ui.open`, `vim.fn.setreg`, `vim.system`, `vim.api.nvim_chan_send` and
    `confirm_popup.confirm` where needed.
- Expose otherwise-local helpers that need testing as `M._name` (e.g. `utils._remove_empty_lines`,
  `utils._get_os`, `iron._py_command`). Don't make them global.

### Unit tests (`-u NONE`)

| Spec | Cases |
|---|---|
| `unit/utils_spec.lua` | `rm_trailing_spaces` (tabs/spaces before `\n`, end of string). `_remove_empty_lines` drops `""` and whitespace-only lines (regression for the `or` bug). `handle_checkbox_line` cycles `- item` → `- [ ] item` → `- [x] item` → `- item` for `-`, `*`, `+`, indented and bare bullets; cursor shifts on add. `handle_checkbox_range` over `'<`/`'>`. `insert_list_bullet()` / `("*")` inserts at the first non-blank and moves the cursor +2 (regression: no global `bullet`). `get_visual_range` single-line and multi-line respect `col_start`/`col_end` (regression). `get_visual_lines`. `copy_relative_path` / `copy_absolute_path` / `copy_dir(true/false)` call `setreg("+", …)` with the right string (stubbed). `show_absolute_path` notifies and does not copy. `pandoc2("docx")` builds `!pandoc % -o "…_<timestamp>.docx"` (stub `vim.cmd`). `sys_app_open`: URL under cursor → `vim.ui.open(url)`; non-existing path → current file dir; visual mode → selection (stub `vim.ui.open`). `execute` / `google` call `vim.ui.open`. `cacheClean` does nothing when the confirm stub returns 0 / 2 (no `os.execute`/`vim.fn.delete` call). `quick_notification` maps `"error"` → ERROR. `vim_opt_toggle("wrap")` flips the option. `toggle_qf` opens/closes the quickfix window. `async_run({"sh","-c","echo x:1:1: E1 msg"})` fills the qflist (wait with `vim.wait`). `select_checkbox` replaces the marker (stub `vim.ui.select`). `show_backlinks` calls telekasten (stub `package.loaded.telekasten`). `create_undo` is a no-op outside insert mode. |
| `unit/astro_spec.lua` | `extend_tbl` deep-merges and accepts nils. `list_insert_unique` keeps order and skips duplicates. `patch_func` passes `orig` and args, and tolerates `orig == nil`. `with_file` writes and reads a temp file and closes it on error. `cmd({"sh","-c","echo hi"})` → `"hi\n"`, failing cmd → nil. `set_mappings`: rhs string, spec table with `desc`, `false` deletes an existing buffer-local map, `ia` creates a buffer-local abbreviation (`maparg(lhs, "i", true)`). `buffer.is_valid` / `has_filetype` / `is_large` on scratch buffers (filetype `bigfile`). `get_icon` returns a non-empty string for every name in the table, with padding. `get_hlgroup("Normal")` returns a table. |
| `unit/confirm_popup_spec.lua` | `parse_choices` (expose as `_parse_choices`): `"&Yes\n&No\n&Cancel"` → labels and keys; no `&` → first letter. Headless fallback: with no UI, `confirm` delegates to the original `vim.fn.confirm` (stub it). `setup()` replaces `vim.fn.confirm`. `quit_all` with a modified named buffer and a confirm stub returning 3 → no write, no quit (stub `vim.cmd`). Returning 1 → `:write` called. |
| `unit/vimfuncs_spec.lua` | `Header_promote()`: `text` → `# text`, `# a` → `## a`, count 2 → `### a`, caps at 6 `#`. `Header_demote()`: `## a` → `# a`, `# a` → `a`. `NumberedList()` over a range → `1. `, `2. `, … with indentation kept. `:Number` command on a range. |
| `unit/os_spec.lua` | With `vim.fn.has` stubbed: `{win64=1}` → `is_win` and not `is_unix`; `{win32=1}` → `is_win`; `{unix=1}` → `is_unix`; `{mac=1, unix=1}` → `is_mac` and `is_unix`. Reload the module per case (`package.loaded["kraxli.os"] = nil`). Also: no `lua/**/*.lua` file outside `kraxli/os.lua` calls `vim.fn.has("win…"/"unix"/"mac")`, and nothing uses a bare `vim.fn.has(...)` as a condition (static scan; catches the truthiness bug). |
| `unit/os_branches_spec.lua` | With `kraxli.os` stubbed to Windows and then to unix: iron sh REPL → `powershell` / `zsh`, R REPL `R.exe` / `R`, python exe `python` / `python3`, visidata `vd.exe` / `vd`; overseer template builders → `Rscript.exe` / `Rscript`, `python.exe` / `python`; org `agenda_files`; `kraxli_vd_cache` command string; blink fuzzy/curl opts; `utils._get_os()`; R.nvim `R_path` / `graphical_device` / `pdfviewer`; json5 `enabled` / `build`. Expose the builders as `M._…` where needed. |
| `unit/term_spec.lua` | `direction` → `win.position` mapping (`vertical`→`right`, `horizontal`→`bottom`, `float`). `send(text, count)` calls `nvim_chan_send` on the right channel and appends `\r` (stub `Snacks.terminal.get` / `nvim_chan_send`). |
| `unit/iron_spec.lua` | Python backend selection with stubbed `vim.fn.executable` / `vim.fn.exepath` / `vim.fs.find`: uv project → `uv run --project <dir> --with ipython ipython --pylab=qt --no-autoindent`; no uv.lock → ipython; no ipython → `python3 -i`; unknown backend errors. `get_vriable_name` in normal mode → `<cword>`. Each REPL helper (`df_head`, `df_columns`, `object_summary`, `file_run`, `reset_clear`, …) sends the right python vs R string (stub `require("iron").core.send`, set `vim.bo.filetype`). `visidata` sends the parquet-export snippet and opens `vd <file>` through `kraxli.term` (stubbed). The sh REPL command is `zsh` on Linux (regression for the `has("win64")` bug). |

### Integration tests (full config)

| Spec | Cases |
|---|---|
| `integration/extras_spec.lua` | `lazyvim.json` extras contain the "Add" list and none of the "Remove" list. `LazyVim.has("fzf-lua") == false`, `vim.g.lazyvim_picker == "snacks"`, `LazyVim.has("noice.nvim")` is disabled, `LazyVim.has("oil.nvim")`, `LazyVim.has("iron.nvim")`. |
| `integration/options_spec.lua` | `vim.o.magic == true`, `conceallevel == 1`, `wrap`, `not swapfile`, `not relativenumber`, `showbreak`, `listchars`, `spellfile` / `thesaurus` point into `stdpath("config")/spell` and the files exist; `vim.g.autoformat == false`, `vim.g.ai_cmp == false`. |
| `integration/filetype_spec.lua` | `vim.filetype.match({ filename = "x.qmd" }) == "quarto"` (also `.Rmd`, `.rmd`), `docker-compose.yml` → `yaml.docker-compose`, `roles/a/tasks/main.yml` → `yaml.ansible`, `.env.local` → `sh`, `x.nf` → `nextflow`, a yaml buffer containing `AWSTemplateFormatVersion:` → `yaml.cfn`. |
| `integration/keymaps_spec.lua` | Encodes the prefix table: every row's key resolves (via `vim.fn.maparg(lhs, mode, false, true)`) to the expected `desc` / rhs. Conflict regressions: no global `n` map on `s`; `sa` = mini.surround add; `gs` = flash; insert `<C-s>`, `<leader>l` (not Lazy), `<leader>pl` (Lazy), `<leader>qq` absent, `<leader>uf` buffer / `<leader>uF` global, `<leader>br` move, `<leader>aa` Antigravity, normal `<Tab>` = oil/NES, `t` `<Esc>` = `<C-\><C-n>`. Buffer-local checks after `:setfiletype python` / `r` / `quarto` / `markdown` (e.g. `<leader>rl` differs per filetype, `<leader>qp` only in quarto/markdown, `fa`/`m`/`pp` **not** mapped in R buffers, no insert-mode `<Space…>` maps in R buffers). Generic check: no two global normal-mode maps where one lhs is a strict prefix of another **outside** the intended prefix groups (catches new timeout clashes). |
| `unit/layout_spec.lua` (static, no nvim state) | Enforces "Where keymaps live": `lua/config/keymaps.lua`, `lua/config/autocmds.lua` and `lua/kraxli/commands.lua` contain no `Snacks.`, no `require("<x>")` other than `kraxli.*` / `lazyvim.util` / `lazy`, and no plugin `:Commands`/`<Plug>` (read the files, match patterns, report the offending line). No `lua/plugins/*.lua` file references a plugin from the "Not ported" list (e.g. `vim-slime`, `neorg`, `avante`, `codecompanion`, `LivePreview`). |
| `integration/autocmds_spec.lua` | The `kraxli_*` augroups exist (`nvim_get_autocmds({ group = … })`). Prose diagnostics are buffer-scoped: open a markdown and a lua buffer and check `vim.diagnostic.is_enabled({ bufnr = md }) == false` while lua is still enabled (regression). `q` in a normal file buffer is mapped buffer-locally. `kraxli_term_esc` sets `t` `<Esc>` passthrough on a `sidekick_terminal` buffer. Autochdir: editing a file in a temp dir with `pyproject.toml` changes cwd there. |
| `integration/commands_spec.lua` | Every command in the "User commands" tables exists (`nvim_get_commands()`; plugin commands after `require("lazy").load({ plugins = {…} })`; buffer-local ones via `nvim_buf_get_commands(buf, {})` after `:setfiletype markdown` / `r`). `PreviewPick` and `KeyMaps` do **not** exist. Behaviour: `:Cd2Nvim` → `getcwd() == stdpath("config")` (regression); `:Number` on 3 lines → `1. `/`2. `/`3. `; `:HeaderPromote`; `:CopyPathAbs` calls `setreg` (stubbed). The cnoreabbrevs `W`, `ww`, `qq`, `X` resolve (`maparg(lhs, "c", true)`). |
| `integration/plugins_smoke_spec.lua` | `require` succeeds for `oil`, `iron.core`, `sidekick`, `quarto`, `r` (if R is installed), `telekasten`, `grug-far`, `quicker`, `smart-splits` (`require("lazy").load` first). `nvim <tmpdir>` equivalent: `:edit <tmpdir>` gives `filetype == "oil"`. |

Integration tests may be skipped (print SKIP, don't fail) when an external tool is missing (`R`, `uv`, `pandoc`, `vd`).

### When to run

- After every implementation step: `tests/run.sh`. A step isn't done while it fails.
- When a test reveals a deviation from the reference that you decide to keep, record it in `DEVIATIONS.md`.
- Never commit tests or code automatically; show the user the results instead.

## LSP, formatting, linting, treesitter

### LSP (`nvim-lspconfig` opts)

- `diagnostics`:
  ```lua
  virtual_text = { current_line = true, severity = { min = vim.diagnostic.severity.HINT } },
  virtual_lines = false, underline = false, severity_sort = true, update_in_insert = false,
  ```
- `codelens.enabled = false`.
- `servers`: `basedpyright` (via `vim.g.lazyvim_python_lsp`), `markdown_oxide`, `typos_lsp`, plus
  what the extras bring (marksman, r_language_server, texlab, taplo, …).
- Copy `after/lsp/basedpyright.lua`, `markdown_oxide.lua`, `taplo.lua` and `typos_lsp.lua` from the reference.
- `texlab.lua`: rewrite the `astrocore.set_mappings` part as buffer-local `vim.keymap.set` for
  `<leader>lB` (TexlabBuild) and `<leader>lF` (TexlabForward).
- Skip `gopls`, `julials`, `metals`, `volar` and `vtsls`.

### Mason `ensure_installed` (append)

- Language servers and tools: `markdown-oxide`, `typos-lsp`, `marksman`, `r-languageserver`, `texlab`, `taplo`
- Linters and formatters: `selene`, `shellcheck`, `sqlfluff`, `black`, `isort`, `prettier`, `shfmt`, `stylua`
- Other: `debugpy`, `tree-sitter-cli`, `markdownlint-cli2`, `markdown-toc`, `copilot-language-server`

### conform

```lua
formatters_by_ft = { python = { "isort", "black" }, lua = { "stylua" }, sh = { "shfmt" },
  sql = { "sqlfluff" }, toml = { "taplo" }, ["*"] = { "injected" } },
default_format_opts = { lsp_format = "fallback" },
formatters = { prettier = { options = { ft_parsers = { markdown = "markdown" } } } }
```
- prettier for js/ts/vue/css/scss/less/html/json/jsonc/yaml/markdown/graphql/handlebars comes from the
  `formatting.prettier` extra.
- Format-on-save stays off (`vim.g.autoformat = false`).
- Add a `:Format` range command (conform async) and `<leader>lf` / `<leader>lI`.

### nvim-lint

```lua
linters_by_ft = { lua = { "selene" }, sh = { "shellcheck" }, sql = { "sqlfluff" } }
linters = { selene = { condition = function(ctx)
  return vim.fs.find("selene.toml", { path = ctx.filename, upward = true, type = "file" })[1] end } }
events = { "BufWritePost", "BufReadPost", "InsertLeave", "TextChanged" }
```

### treesitter (LazyVim main-branch opts: `{ enable, disable }`)

```lua
highlight = { disable = { "csv", "tsv" } }
indent = { disable = { "yaml" } }
ensure_installed = { "r", "rnoweb", "latex", "csv", "julia", "python", "bash", "yaml", "markdown", "markdown_inline", "html", "css", "vimdoc" }
```
Extend `ensure_installed` with `opts_extend`; don't replace it.

## Verification checklist (run after implementing)

0. `tests/run.sh` passes (see "Tests").
1. `nvim --headless "+Lazy! sync" +qa` and `:checkhealth` show no errors.
2. `nvim --headless -c 'lua print(vim.inspect(require("lazyvim.util").opts("sidekick.nvim").cli.tools))' -c q` lists claude/gemini/antigravity/agy/copilot.
   Every function from "Helper functions" exists: check `vim.tbl_keys(require("kraxli.utils"))`,
   `require("kraxli.astro")`, `require("kraxli.term")`, `require("kraxli.confirm_popup")`, and
   `exists("*Header_promote")`.
   Smoke-test `:ShowPathAbs`, `<F3>` on a URL, `<leader>ya`, `<leader>zt` on a bullet, `<leader>zb`, `:Pandoc2Html` (if pandoc is installed).
3. These keys resolve to exactly one mapping in the expected buffer (`:verbose map`): `s` (nothing global), `sa`, `<leader>r` (python vs R vs quarto buffers), `<leader>q`, `<leader>l`, `<leader>o`, `<leader>t`, `<leader>T`, `<leader>m`, `<Tab>`, `<C-.>`, `<C-s>` (insert = native), `<Esc>` in terminal / sidekick / lazygit.
4. `nvim .` opens oil (not neo-tree). `<Tab>` toggles oil. `gd` toggles the detail view.
5. In a uv project `.py`: `<leader>rR` starts `uv run … ipython`, `<leader>rl` sends a line, `<leader>rv` on a dataframe opens visidata.
6. Cmdline: `:e <Tab>` shows the blink menu, `<Esc>` cancels, `<Right>` accepts ghost text.
7. Nothing was committed or pushed.
