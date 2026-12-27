-- window navigation / resizing (kitty aware)
-- smart-splits v2: `at_edge` moved to `move.at_edge`; kitty support is the separate backend-kitty plugin
return {
  "smart-splits-nvim/smart-splits.nvim", -- new repository (was mrjones2014/smart-splits.nvim)
  lazy = false,
  dependencies = {
    {
      "smart-splits-nvim/backend-kitty",
      module = "smart-splits-backend-kitty",
      build = "./kitten/install_relative_resize.lua", -- replaces the old ./kitty/install-kittens.bash
      opts = {},
    },
  },
  opts = {
    move = { at_edge = "stop" }, -- old `at_edge = "stop"`
    -- only active when kitty has remote control enabled (KITTY_LISTEN_ON); silent otherwise
    mux = { backend = "smart-splits-backend-kitty", warn_if_unusable = false },
  },
  -- stylua: ignore
  keys = {
    { "<C-h>", function() require("smart-splits").move_cursor_left() end, desc = "Go to left window" },
    { "<C-j>", function() require("smart-splits").move_cursor_down() end, desc = "Go to lower window" },
    { "<C-k>", function() require("smart-splits").move_cursor_up() end, desc = "Go to upper window" },
    { "<C-l>", function() require("smart-splits").move_cursor_right() end, desc = "Go to right window" },
    { "<C-Up>", function() require("smart-splits").resize_up(2) end, desc = "Resize split up" },
    { "<C-Down>", function() require("smart-splits").resize_down(2) end, desc = "Resize split down" },
    { "<C-Left>", function() require("smart-splits").resize_left(2) end, desc = "Resize split left" },
    { "<C-Right>", function() require("smart-splits").resize_right(2) end, desc = "Resize split right" },
  },
}
