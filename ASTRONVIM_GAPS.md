# AstroNvim keymaps and commands missing in LazyVim

As of 2026-12-23 (updated after adding keys the same day), from a runtime comparison of both configs (keymaps in normal, visual, insert, terminal and
operator-pending mode, and user commands). Of about 150 differences, only three are your own AstroNvim
customisations without a LazyVim counterpart. Everything else is an AstroNvim default that was deliberately
not ported, and LazyVim almost always has its own key for it.

## 1. Your own AstroNvim mappings missing in LazyVim (real gaps)

All three are now added (2026-12-23):

| AstroNvim | Function | LazyVim |
|---|---|---|
| Visual `<C-Up/Down/Left/Right>` | Switch to block selection and extend it | **added**, same keys |
| Terminal `<C-BS>` | Leave terminal mode | **added**, same key (also `<Esc><Esc>`) |
| `<leader>zx` | Paste image (img-clip) | **added**, same key (also `<leader>P`) |

`<C-Tab>` for Oil is also missing in LazyVim, but that was your choice: LazyVim uses `<M-BS>` / `<leader>O`.

## 2. AstroNvim defaults not ported

`DEVIATIONS.md`: "AstroNvim defaults … are generally not re-created".

| AstroNvim | Function | LazyVim instead |
|---|---|---|
| `<leader>w` | Save | **not added: taken** (LazyVim's window group `<leader>w…`); `:w` |
| `<leader>c` | Close buffer | `<leader>bd` |
| `<leader>bc` / `bC` | Close all others / all | `<leader>bo` / – |
| `<leader>bs…` | Sort buffers | **added as `<leader>bO`** (pick: extension, directory, relative directory, buffer number, tabs) |
| `<b` / `>b` | Move buffer | `<leader>br` / `bl` |
| `<leader>/` | Comment | `gcc` / `gc` |
| `<leader>h` | Dashboard | **added**, same key |
| `\` / `\|` | Split | `<leader>-` / `<leader>\|`, your `<leader>uv` |
| `gl` | Line diagnostics | `<leader>cd` |
| `[r` / `]r` | Previous / next reference | **added**, same keys (also `[[` / `]]`) |
| Insert `<C-s>` | Signature help | **added**, same key (also `<C-k>`) |
| Visual `<Tab>` / `<S-Tab>` | Indent, selection kept | **added**, same keys (visual only) |
| `<F7>`, insert `<C-'>` | Terminal | **`<F7>` added** (2026-12-25; normal, insert, terminal; debugger stop moved to `<S-F5>` only); `<C-/>` (bottom), `<M-;>` (right; replaced `<C-'>`) |
| `<leader>f'` `fO` `fa` `fh` `fl` `fm` `fu` `f<CR>` | Marks, old files (cwd), config files, help, lines, man pages, undo, resume | `sm`, `fR`, `fC`, `sh`, `f/`, `sM`, `su`, `fx` |
| `<leader>gc` / `gC` `gt` `gT` `go` | Commits (repo / file), status, stash, browse | `gl` / `gf`, `gs`, `gS`, `gB` |
| `<leader>pa` `pi` `pM` `pU` `ps` | Package updates | `pS`, `pu`, `pm` |
| `<leader>S.` `SD` `SF` `Sf` `St` | resession sessions (incl. per directory) | persistence (`<leader>qs`/`ql`/`qS` …) |
| `<leader>u>` `uV` `uu` `uy` `u\|` | Fold column, virtual lines, URL highlight, syntax per buffer, indent guides | only `ug` (= `u\|`) |
| `<leader>dE` `dh` `dp` `dq` `dQ` `dR`, Shift-F keys | DAP | `<leader>de`, `dw`, `dP`, `dt`, `dr` |
| `<leader>tn` / `tu` | node / gdu terminal | dropped |
| `<leader>l…` | LSP | removed on 2026-12-23; LazyVim's `<leader>c…` |

The `a*`/`i*` text objects (`a,` `i_` …) are not missing: LazyVim's mini.ai handles every punctuation
character without explicit mappings.

## 3. Commands

| AstroNvim | LazyVim |
|---|---|
| `NumberedList` | `:Number` |
| `Aerial…` | outline.nvim (`<leader>cs`) |
| `ToggleTerm`, `TermExec` | Snacks terminal (`<leader>t…`) |
| `VenvSelect` | uv.nvim (`<leader>v…`) |
| `MasonTools…` | Mason `ensure_installed` |
| `Glow`, `Markmap…`, `RenderMarkdown` | dropped (markdown-preview only) |
| `Calendar…` | present, loads with obsidian |
| `GuessIndent` (detects a file's indentation) | **missing**, no counterpart |
| `HighlightColors` (colours hex codes) | **missing**; LazyVim extra `util.mini-hipatterns` would replace it |
| `Codesettings` | similar: LazyVim's `neoconf` |
| `Astro…`, old `Overseer…` v1 commands, `Tutor` | not relevant |
