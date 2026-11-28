-- telekasten + calendar (old telekastenX.lua); telescope only as its dependency
local prefix = "<leader>z"
vim.g.calendar_keys = {
  goto_next_month = "<C-Right>",
  goto_prev_month = "<C-Left>",
  goto_next_year = "C-Down",
  goto_prev_year = "<C-Up>",
  goto_today = "t",
}
local tk = function(fn, args) return function() require("telekasten")[fn](args) end end

return {
  "renerocksai/telekasten.nvim",
  dependencies = { "nvim-telescope/telescope.nvim", "nvim-telekasten/calendar-vim" },
  ft = { "markdown", "vimwiki", "text", "telekasten" },
  cmd = { "Telekasten", "Tk", "Calendar", "CalendarT", "CalendarH" },
  -- stylua: ignore
  keys = {
    { prefix .. "#", tk("show_tags", { i = false }), desc = "Show tags" },
    { prefix .. "B", function() require("kraxli.utils").show_backlinks() end, desc = "Show back links" },
    { prefix .. "c", tk "show_calendar", desc = "Show calendar" },
    { prefix .. "C", "<cmd>CalendarT<CR>", desc = "Calendar" },
    { prefix .. "f", "", desc = "+find / search" },
    { prefix .. "f#", tk("show_tags", { i = false }), desc = "Find tags" },
    { prefix .. "fd", tk "find_daily_notes", desc = "Find daily note" }, -- old: find_dialy_notes (typo)
    { prefix .. "ff", tk "find_notes", desc = "Find note" },
    { prefix .. "fF", tk "find_friends", desc = "Find friends" },
    { prefix .. "fg", tk "search_notes", desc = "Search notes" },
    { prefix .. "fw", tk "find_weekly_notes", desc = "Find weekly note" },
    { prefix .. "i", tk("insert_link", { i = false }), desc = "Insert link" },
    { prefix .. "I", tk("insert_img_link", { i = true }), desc = "Insert image link" },
    { prefix .. "J", tk "paste_img_and_link", desc = "Paste img & link" },
    { prefix .. "l", tk "follow_link", desc = "Follow link" },
    { prefix .. "n", tk "new_note", desc = "New note" },
    { prefix .. "N", tk "new_templated_note", desc = "New template note" },
    { prefix .. "m", tk "browse_media", desc = "Browse media" },
    { prefix .. "p", tk "preview_img", desc = "Preview img" },
    { prefix .. "r", tk "rename_note", desc = "Rename this note" },
    { prefix .. "T", tk "goto_today", desc = "Goto today" },
    { prefix .. "W", tk "goto_thisweek", desc = "Goto this week" },
    { prefix .. "y", tk "yank_notelink", desc = "Yank note link" },
    { prefix .. "z", tk "panel", desc = "Panel" },
    { prefix .. "x", "<cmd>PasteImage<cr>", desc = "Paste Image" }, -- old :PasteImg didn't exist
    { "<c-space>", tk "toggle_todo", desc = "Toggle checkbox" },
    { "<c-space>", tk("toggle_todo", { v = true }), mode = "v", desc = "Toggle checkbox" },
    { "]]", "<cmd>Telekasten insert_link<CR>", mode = "i", ft = { "markdown", "telekasten" }, desc = "Telekasten insert link" },
  },
  init = function()
    vim.api.nvim_create_user_command("Tk", "Telekasten", { desc = "Telekasten" })
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("kraxli_telekasten", { clear = true }),
      pattern = "telekasten",
      command = "set filetype=markdown syntax=markdown",
    })
  end,
  opts = function()
    local home = vim.g.dirPkd and vim.fn.expand(vim.g.dirPkd) or "."
    return {
      home = home,
      take_over_my_home = false,
      auto_set_filetype = false,
      dailies = home .. "/daily",
      weeklies = home .. "/weekly",
      templates = home .. "/templates",
      image_subdir = "img",
      extension = ".md",
      new_note_filename = "uuid-title",
      uuid_type = "%Y%m%d",
      uuid_sep = "-",
      follow_creates_nonexisting = true,
      dailies_create_nonexisting = true,
      weeklies_create_nonexisting = true,
      template_new_note = home .. "/templates/telekasten_base.md",
      image_link_style = "markdown",
      plug_into_calendar = true,
      calendar_opts = { weeknm = 4, calendar_monday = 1, calendar_mark = "left-fit" },
      close_after_yanking = false,
      insert_after_inserting = true,
      tag_notation = "#tag",
      command_palette_theme = "ivy",
      show_tags_theme = "ivy",
      subdirs_in_links = true,
      template_handling = "smart",
      new_note_location = "smart",
      rename_update_links = true,
    }
  end,
}
