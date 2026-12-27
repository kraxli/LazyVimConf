# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

## Installation

```sh
git clone --recurse-submodules https://github.com/kraxli/LazyVimConf.git ~/.config/nvim
cd ~/.config/nvim
git remote add lazyvim-starter https://github.com/LazyVim/starter.git   # the original template (see below)
git remote -v
nvim   # first start installs all plugins at the versions in lazy-lock.json
```

`lua/user` (personal settings: `vim.g.dirPkd`, AI ignore list, …) is the git submodule
[`kraxli/local-nvim`](https://github.com/kraxli/local-nvim). If you cloned without `--recurse-submodules`:

```sh
git submodule update --init
```

## Updating

There are two different things to update:

| What | Where it comes from | How often | How |
|---|---|---|---|
| **LazyVim and all other plugins** | GitHub, managed by lazy.nvim; versions pinned in `lazy-lock.json` | often | options A–C below |
| **The starter template** (`init.lua`, `lua/config/lazy.lua`, empty config files) | [LazyVim/starter](https://github.com/LazyVim/starter) | rarely (months) | option E |

lazy.nvim checks for updates in the background (`checker.enabled = true` in `lua/config/lazy.lua`, no
notification); the `:Lazy` window and the lazy icon in the status line show when updates exist.

### A. See what's new (changes nothing)

```vim
:Lazy check          " fetch and list plugins with updates (`C` in the :Lazy window)
:Lazy log            " the new commits of each plugin (`L`; `gl` = one plugin)
```

In the `:Lazy` window, `<CR>` on a plugin shows its details and new commits. LazyVim's own changes are in
`~/.local/share/nvim/lazy/LazyVim/NEWS.md` (shown once by itself after an update; `:LazyExtras` and
`:checkhealth lazyvim` also help) and on the [releases page](https://github.com/LazyVim/LazyVim/releases).

### B. Update everything (the usual way)

```vim
:Lazy update         " or `U` in the :Lazy window
```

Updates all plugins, including LazyVim, and writes the new commits to `lazy-lock.json`.
`:Lazy sync` does the same and also installs missing / removes unused plugins.

### C. Update only some plugins

```vim
:Lazy update LazyVim                 " only LazyVim
:Lazy update snacks.nvim blink.cmp   " several plugins
```

In the `:Lazy` window: `u` on a plugin's line updates just that plugin.

From the shell (no UI; useful for scripts). Note that `"+Lazy! update"` without names updates **all** plugins:

```sh
nvim --headless -c 'lua require("lazy").update({ plugins = { "LazyVim" }, wait = true, show = false })' +qa
```

### D. After every update: check, then commit

```sh
cd ~/.config/nvim
tests/run.sh                                       # must end with ALL TESTS PASSED
nvim +'checkhealth which-key lazy lazyvim'          # no errors, no overlapping keymaps
git diff lazy-lock.json                            # which plugins changed
git add lazy-lock.json lazyvim.json && git commit -m "Update plugins" && git push
```

`lazyvim.json` changes too when LazyVim's news has been read or extras were toggled (`:LazyExtras`).

**Something broke?** Go back to the committed versions:

```sh
git checkout lazy-lock.json      # not committed yet: the previous versions
# or: git checkout <commit> -- lazy-lock.json   (versions of an older commit)
nvim +'Lazy! restore' +qa        # sets every plugin to the commit in lazy-lock.json
```

To roll back a single plugin: `:Lazy` → `r` on its line (restore), or pin it in its spec with
`commit = "<sha>"` / `version = "<tag>"` until the problem is fixed upstream.

**Other machine:** `git pull` (and `git submodule update`), then `:Lazy restore` installs exactly the
committed versions. Don't run `:Lazy update` there, or the two machines drift apart.

### E. Update from the starter template (rarely)

The starter is only the skeleton; LazyVim itself comes in through `:Lazy update`. Check it every few months:

```sh
cd ~/.config/nvim
git fetch lazyvim-starter
git log --oneline HEAD..lazyvim-starter/main    # empty = nothing to do
git diff HEAD...lazyvim-starter/main            # what it would change
git merge lazyvim-starter/main                  # only if something is listed; fix conflicts, keep own settings
tests/run.sh && git push
```

The histories are already connected, so `--allow-unrelated-histories` is no longer needed (it was only for
the very first merge).

### F. New LazyVim extras

`:LazyExtras` lists all extras (enabled ones marked, recommended ones flagged). `x` on an extra toggles it and
writes `lazyvim.json`; restart Neovim, then run the checks in D. New extras and breaking changes are listed
in LazyVim's `NEWS.md`.

### Adding user settings

The settings live in the `lua/user` submodule (see Installation). To use your own repository instead:

```sh
git submodule set-url lua/user https://github.com/<git_user>/<your_local_nvim_repo>.git
git submodule update --init --remote lua/user
```

## Org files: deleting a task

Put the cursor on the task's heading line (or anywhere inside the task), then:

| Key | Deletes | Use when |
|---|---|---|
| `dar` | the task with its text **and all its sub-tasks** | the normal way |
| `dah` | only the task's own heading and text; sub-tasks stay | you want to keep the sub-tasks |
| `<leader>ohd` | the same as `dar`; paste it elsewhere with `<leader>ohp` | moving a task by hand |

`dar` and `dah` are ordinary Vim deletes: `u` undoes them, `p` pastes the task again.

To keep a record instead of deleting:

- `<leader>o$` moves the task to the archive file.
- `<leader>ohA` adds the `ARCHIVE` tag: the task stays folded and is left out of searches.
