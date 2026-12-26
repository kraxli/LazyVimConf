# 💤 LazyVim

A starter template for [LazyVim](https://github.com/LazyVim/LazyVim).
Refer to the [documentation](https://lazyvim.github.io/installation) to get started.

## Installation and Updates

### Clone git repository and add original LazyVim as a remote

```bash 
  git clone https://github.com/kraxli/LazyVimConf.git ~/.config/nvim
  cd ~/.config/nvim
  git remote add LazyVimStarter https://github.com/LazyVim/starter.git
  git remote -v
```

### Update LazyVim

```
  :Lazy update
```

Or merge upstream changes from LazyVimStarter into your local repository:
```bash
  git fetch upstream
  git merge upstream/main --allow-unrelated-histories
  git push origin main
```

### Adding user settings

```sh
  git clone https://github.com/<git_user>/<your_local_nvim_repo.git>  ~/.config/nvim/lua/user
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
