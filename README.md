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
