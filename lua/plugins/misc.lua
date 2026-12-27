-- misc plugins (old helpview.lua, kitty-scrollback.lua, package-info.lua)
return {
  { "OXY2DEV/helpview.nvim", ft = "help", opts = { preview = { icon_provider = "mini" } } },
  {
    "mikesmithgh/kitty-scrollback.nvim",
    cmd = { "KittyScrollbackGenerateKittens", "KittyScrollbackCheckHealth", "KittyScrollbackGenerateCommandLineEditing" },
    event = "User KittyScrollbackLaunch",
    opts = {},
  },
  {
    "vuki656/package-info.nvim",
    dependencies = { "MunifTanjim/nui.nvim" },
    event = "BufRead package.json",
    opts = { hide_up_to_date = true },
  },
}
