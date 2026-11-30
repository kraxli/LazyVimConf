-- Git changes are shown by colouring the line number (AstroNvim setup: no sign column).
-- Changed (not committed) lines: strong yellow on dark backgrounds, dark green on light ones (user request);
-- added / deleted lines keep the colorscheme's green / red.
local change_nr = {
  dark = { fg = "#ffd700" },
  light = { fg = "#1b5e20" },
}

local function set_change_nr()
  local hl = change_nr[vim.o.background] or change_nr.dark
  -- staged = still not committed: same colour; changedelete = changed + lines removed below
  for _, g in ipairs {
    "GitSignsChangeNr",
    "GitSignsChangedeleteNr",
    "GitSignsStagedChangeNr",
    "GitSignsStagedChangedeleteNr",
  } do
    vim.api.nvim_set_hl(0, g, hl)
  end
end

return {
  "lewis6991/gitsigns.nvim",
  init = function()
    local group = vim.api.nvim_create_augroup("kraxli_gitsigns", { clear = true })
    vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = set_change_nr })
    vim.api.nvim_create_autocmd("OptionSet", { group = group, pattern = "background", callback = set_change_nr })
    set_change_nr()
  end,
  opts = {
    signcolumn = false,
    numhl = true,
    current_line_blame_opts = { ignore_whitespace = true },
  },
}
