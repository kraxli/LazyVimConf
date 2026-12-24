# CLAUDE.md — kraxli's Neovim config (LazyVim)

`~/.config/nvim` is a **LazyVim v16** config (Neovim 0.13). It was migrated from kraxli's AstroNvim v6
config; everything that deliberately differs from that config, and why, is in **`DEVIATIONS.md`** (the
history; keep it in sync). This file describes the **current state** and the rules for changing it.
For general LazyVim/Neovim API questions use the `neovim` skill (`~/.claude/skills/neovim`).

## Ground rules

- **Never `git commit` / `git push`** unless the user explicitly asks.
- **Read-only reference:** `~/.config/nvim-reference-astro` (= `~/.config/nvim-astro`, upstream
  github.com/kraxli/AstroNvimUser). Never edit it. Never write into the notes home (`~/Gdrive/PKD`) from
  tests or checks; use temp dirs.
- **LazyVim conventions:** don't edit `~/.local/share/nvim/lazy/LazyVim`; override from `lua/plugins/`.
  Extend lists with `opts = function(_, opts) … end` or rely on `opts_extend`. Prefer LazyVim defaults;
  only override what the user asked for (a duplicate of a LazyVim default is clutter, not a setting).
- **Where things live** (enforced by `tests/unit/layout_spec.lua`):
  - A keymap / autocmd / user command that calls a plugin (`require("x")`, `Snacks.*`, a plugin `:Cmd`,
    `<Plug>`) lives in **that plugin's file** in `lua/plugins/`: spec `keys`, a `FileType` autocmd created in
    the spec's `init` (augroup `kraxli_<name>`), or the plugin's own keymap opts. Group keys use a
    `"+Name"` desc.
  - `lua/config/keymaps.lua`, `autocmds.lua` and `lua/kraxli/commands.lua` are **plugin-free** (plus
    overrides of LazyVim *core* keymaps). Options/filetypes: `lua/config/options.lua`.
- **No Vimscript functions:** helpers are Lua (Vimscript callbacks for plugins = `v:lua.require'…'.fn`).
- **OS checks** only via `require("kraxli.os")` (`is_win`/`is_unix`/`is_mac`); never use a bare
  `vim.fn.has(...)` as a condition (0 is truthy). Enforced by `tests/unit/os_spec.lua`.
- **Every behaviour change** (vs. AstroNvim or vs. LazyVim defaults) gets an entry in `DEVIATIONS.md`.
- **Done = `tests/run.sh` passes** and `:checkhealth which-key` reports no overlapping/duplicate keymaps.

## Layout

```
init.lua, lazyvim.json (extras), lazy-lock.json      -- commit both with config changes
snippets/                  own snippets, VS Code JSON (<lang>.json: markdown, quarto, org, r, vue); + friendly-snippets
spell/                     en.utf-8.add(.spl/.sug), mthesaur.txt (de.utf-8.spl lives in stdpath("data")/site/spell)
after/lsp/*.lua            basedpyright, taplo, typos_lsp, texlab (settings only)
after/queries/markdown/    highlight/injection extensions
queries/markdown_inline/   matchup.scm (fast-compiling replacement of vim-matchup's query)
lua/user/settings.lua      kraxli's personal settings (vim.g.dirPkd, fileIds, dirOnedrive, dirDbox, kraxli_ai_ignore, kraxli_ai_ignore_model); loaded first in options.lua
lua/config/                options.lua, keymaps.lua, autocmds.lua, lazy.lua
lua/kraxli/                ported helpers (namespaced to avoid module clashes)
  utils.lua                all old utils functions (paths, pandoc, checkboxes, sys_app_open, …)
  commands.lua             plugin-free user commands + cnoreabbrevs (expand only at the start of the : command line)
  markdown.lua             header_promote / header_demote / numbered_list (Lua ports of the old Vimscript)
  confirm_popup.lua        popup replacement for vim.fn.confirm (setup() called from keymaps.lua)
  iron.lua                 REPL helpers + python backend selection (uv / ipython / python)
  term.lua                 terminal helpers on Snacks.terminal (open/toggle/send/pick)
  notes.lua                telekasten behaviour on obsidian.nvim (weekly notes, links, calendar, panel)
  grug.lua                 shared grug-far opener
  ai_guard.lua             vim.g.kraxli_ai_ignore (user/settings.lua): files no AI client sees (copilot, sidekick, codecompanion), except the codecompanion model in vim.g.kraxli_ai_ignore_model
  inlay_hints.lua          insert LSP inlay hints into the buffer (`<leader>ch` line / `cH` buffer)
  done_items.lua           done list items (`- [x] …`) italic + faded in markdown/text/org (decoration provider)
  whichkey.lua             cursor for the which-key popup (<Down>/<C-j>/<Up>/<C-k> move, <CR>/<C-l> run, <Left>/<C-h> back)
  os.lua                   OS checks
  icons.lua                AstroNvim's icon set (data; used by plugins/icons, blink, neo-tree, trouble, options)
lua/plugins/               one file per plugin/topic (see below)
tests/                     run.sh, harness.lua, unit/*_spec.lua (-u NONE), integration/*_spec.lua (full config)
```

Plugin files: `snacks` (picker extras, terminals, spelling, image hover, `q`-close + lazygit-Esc autocmds,
which-key groups), `bufferline`, `persistence`, `smart-splits` (+ kitty backend), `flash`, `gitsigns`,
`trouble`, `colorscheme` (catppuccin-macchiato), `icons` (LazyVim icons = AstroNvim's), `mini` (surround/move/snippets/icons/indentscope/ai),
`noice`, `oil`, `neo-tree`, `grug-far`, `sidekick`, `codecompanion`, `blink` (blink + copilot.lua + sources), `iron`, `r`,
`quarto`, `uv`, `venv-selector` (disabled), `dap`, `lsp` (lspconfig + mason), `conform`, `lint`,
`treesitter`, `sql`, `rest` (kulala group label), `neotest`, `refactoring`, `overseer`, `outline` (quarto-aware `<leader>cs`), `org`, `obsidian`, `writing` (abolish,
markdown-preview, img-clip, bullets, table-mode), `prose-mode`, `git` (neogit + codediff), `quickfix`
(quicker), `neogen`, `editing` (easy-align, rainbow, matchup), `misc` (helpview, kitty-scrollback,
package-info), `auto-save`, `yanky` (yank history only).

## Extras (`lazyvim.json`)

ai.copilot, ai.sidekick, coding.{mini-snippets, mini-surround, neogen}, dap.{core, nlua},
editor.{mini-move, neo-tree, outline, overseer, refactoring, snacks_picker}, formatting.prettier,
lang.{cmake, docker, git, json, markdown, python, r, sql, tex, toml, yaml}, lsp.neoconf, test.core,
ui.{mini-indentscope, treesitter-context}, util.rest.

## Key decisions (details and reasons in DEVIATIONS.md)

- **UI like LazyVim:** noice messages, noice cmdline at the bottom (`vim.g.kraxli_cmdline = "classic"`,
  `"popup"` = LazyVim popup), snacks notifier defaults, LazyVim blink cmdline completion
  with the old cmdline keys (`<Up>/<C-k>`, `<Down>/<C-j>`, `<Tab>`, `<Left>/<Esc>`, `<CR>`, `<Right>`).
  noice hides basedpyright's LSP progress. Thin indent-scope line (`▏`). AstroNvim's icons
  (`kraxli/icons.lua`); git changes = coloured line numbers (gitsigns `numhl`, no sign column; changed lines
  `#ffd700` dark / `#1b5e20` light).
- **One tool per job:** snacks picker (no telescope/fzf), oil + neo-tree (no mini.files), gitsigns (no
  mini.diff), ruff only for Python format/imports (+ basedpyright), marksman only for markdown
  (`markdown_oxide` disabled), uv.nvim for venvs (venv-selector disabled), markdown-preview only (no
  render-markdown/glow/markmap), quicker only (no bqf; `-`/`|` split keys in qf), LazyVim commenting.
- **Git:** lazygit with all LazyVim keys (`<leader>gg`/`gG`, `<leader>tl`), Neogit on
  `<leader>gN`/`<S-Tab>`/`<leader>gn`, codediff `<leader>D…`, snacks gh pickers `<leader>gi/gI/gp/gP`.
- **Notes:** obsidian.nvim configured like the old telekasten (vault `vim.g.dirPkd`, `daily/`, `weekly/`,
  `templates/telekasten_base.md`, `img/`, `%Y%m%d-title` names, plain `[[path]]` links, no frontmatter/UI,
  no default buffer keymaps); only loads when the vault exists.
- **org.nvim:** default keymaps except `open_at_point = { "<CR>", "gx" }` (global `<leader>oo` = gtd file).
- **Project cwd:** single owner = `kraxli_autochdir` (BufEnter → `LazyVim.root()`, real files only, never
  `$HOME` or `/`); `<leader>fp` = snacks projects picker with the same markers.
- **Python REPL:** iron (`<leader>r…` in python/quarto); quarto runner keys win in quarto buffers.
- Kept AstroNvim-style choices: `cmdheight=0`, `wrap`, no `relativenumber`, `conceallevel=1`, custom listchars/showbreak,
  no swapfile, diagnostics virtual text on current line only / no underline, `<C-s>` unmapped (normal; insert = signature help),
  `<leader>uf`=buffer / `uF`=global, `q` closes file buffers (`Q` records).

## Leader prefixes

| Prefix | Owner |
|---|---|
| `a` | AI / sidekick (`aa` Antigravity, `aC` Claude, `ac` Copilot CLI, `a<CR>` toggle, `ae` apply NES, …) |
| `A` | neogen annotate |
| `C` | codecompanion, mirrors `a` (`C<CR>` toggle, `Ct`/`Cv`/`Cf` add, `Ci` inline edit, …); `<C-,>` toggle (sidekick: `<C-.>`) |
| `b` | buffers (`br`/`bl` move, `bR`/`bL` close right/left, `bs`/`bS` scratch, `b.`/`bf` picker, `bO` sort) |
| `c`, `d`, `s`, `u`, `w`, `x` | LazyVim (code, debug, search + grug variants `sr/se/sf/sx/sS`, UI toggles, windows, lists) |
| `D` | codediff |
| `e` / `E` | neo-tree / toggle focus |
| `f` | find (LazyVim + `fw`/`fW` grep root/cwd (= `sg`/`sG`), `fc` commands / `fC` config files, `fk` keymaps, `fj` jumps, `fs` spelling, `fo` smart, `ft` terminals, `fn` notifications, `fx` resume, `fy` yank history, …) |
| `g` | git (see above) |
| `h` | dashboard (AstroNvim key) |
| `i` | snacks image hover |
| `l` | free (LSP = LazyVim's `<leader>c…` + `cu` references, `ch`/`cH` insert inlay hints, `cI` Conform info; LaTeX = vimtex `,l…`); Lazy is `<leader>pl` |
| `m` | overseer |
| `n` / `N` | new file / new tab |
| `o` | org.nvim (+ global `oo` gtd file) |
| `p` / `P` | packages (`pl`, `pu`, `pS`, `pm`) / paste image |
| `q` / `Q` / `qq` | quarto (buffer-local) / quit with save popup / LazyVim quit all |
| `r` / `R` | REPL (buffer-local per filetype) / refactoring + kulala rest (`.http` buffers) |
| `S` | sessions |
| `t` / `T` | terminals / neotest |
| `v` / `V` | python env (uv) / markdown preview |
| `y` | yank paths |
| `z` | notes (obsidian with the telekasten keys), `zx` paste image, text helpers (`zt` checkbox (also `<C-Space>` in list buffers), `zh/zH` headers, `zw`, `zb`) |
| `.` / `<CR>` | set cwd to file dir / next `<++>` template |

## Tests & verification

- `tests/run.sh` (add `--unit` for unit only). Unit specs run with `-u NONE`; integration specs load the
  full config. Tests never touch the network, the clipboard (stub `setreg`) or real files.
- Integration specs call `T.boot()`: headless Neovim never fires `VeryLazy`, so it triggers `UIEnter`
  and waits for `config.keymaps`/`config.autocmds`. Use `T.load(name)` to load lazy plugins, `T.file()`
  for real files (FileType autocmds).
- After plugin changes: `nvim --headless "+Lazy! sync" +qa`; check `:checkhealth which-key lazy`.
- Verify "no behaviour change" claims against the **merged** opts at runtime
  (`require("lazyvim.util").opts("<plugin>")`), not by grepping LazyVim sources (names like `ruff` or
  `css` appear there in other roles).

## Gotchas

- `LazyVim.safe_keymap_set` skips a LazyVim core keymap when a plugin spec defines the same lhs, so don't
  also `del()` such keys in keymaps.lua (that would delete the plugin's mapping).
- LSP servers configured in `nvim-lspconfig` `opts.servers` are installed by mason-lspconfig
  automatically; mason-lspconfig v2 also auto-enables every *installed* server, so disable unwanted ones
  with `server = { enabled = false }`.
- obsidian.nvim validates its config strictly (e.g. `picker.name = "snacks.picker"`) and its workspace
  path must exist; a config error makes headless runs hang on the error prompt.
- Nerd Font glyphs in private-use codepoints can get lost when written through some tools; prefer
  copying them from existing files or writing Lua byte escapes.
- Open user decision: blink insert ghost text and copilot ghost text can overlap (left as is).
