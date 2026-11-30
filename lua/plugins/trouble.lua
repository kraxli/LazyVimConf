local icons = require "kraxli.icons"

return {
  "folke/trouble.nvim",
  opts = {
    keys = { ["<Esc>"] = "close", ["<C-E>"] = "cancel" },
    -- AstroNvim's fold/folder icons
    icons = {
      indent = { fold_open = icons.FoldOpened, fold_closed = icons.FoldClosed },
      folder_closed = icons.FolderClosed,
      folder_open = icons.FolderOpen,
    },
  },
}
