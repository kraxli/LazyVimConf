-- directories
dirGdrive = "~/Gdrive/"
dirDbox = "~/Dropbox/"
dirOnedrive = "/home/dave/OneDrive/"
dirDrive = dirGdrive
dirPkd = dirGdrive .. "PKD"
dirNvim = "~/.config/nvim"
dirLvimConf = "~/.config/lvim"
fileIds = "/02_Documents/cr_ids/id.txt"


-- directories for vimscript
vim.g.dirDbox = dirDbox
vim.g.dirOnedrive = dirOnedrive
vim.g.dirPkd = dirPkd
vim.g.Nvim = dirNvim
vim.g.dirBlog = dirGdrive .. "PKD/blog_posts/"
vim.g.sufixOut = "out/"

-- kraxli/vim-snips
vim.g.dir_screenshots = "/home/dave/Pictures"
vim.g.dir_board = ""
vim.g.signature = "David Scherrer"

-- key mappings:

-- vim.api.nvim_set_keymap(
-- 	"n",
-- 	"<localleader>id",
-- 	"<cmd>execute('e " .. dirOnedrive .. fileIds .. "')<cr>",
-- 	{ noremap = false, silent = false }
-- )


-- -- explicit returns
-- local M = {}
--
-- M.dirPkd = vim.g.dirPkd
--
-- return M
