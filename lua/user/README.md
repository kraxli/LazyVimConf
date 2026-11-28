# local-nvim

my local settings for neovim

## Installations

### Installation way 1

clone this repo into the lua file of your `.config/nvim`

```sh
  git clone https://github.com/kraxli/local-nvim.git  ~/.config/nvim/lua/user
```

### Installation way 2

or in a special folder, e.g. `~/.config/nvim.local`

```sh
  git clone https://github.com/kraxli/local-nvim.git  ~/.config/nvim.local
```

and add 

```lua
  vim.opt.rtp:append("~/.config/nvim.local")
```

to your `init.lua` file

### Installation way 3 - add it as submodule

```bash
git submodule add  https://github.com/kraxli/local-nvim.git ~/.config/nvim/lua/user/
```

