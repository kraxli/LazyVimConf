-- git tools: lazygit (LazyVim keys, kept fully: <leader>gg / <leader>gG / <leader>tl), gitsigns (hunks/blame),
-- Neogit (status/commit; old neogit.lua), codediff (diffs/history/conflicts; old codediff.lua),
-- snacks gh pickers (<leader>gi/gI/gp/gP). util.gh (gh.nvim + litee) is not used.
local prefix = "<leader>D"

local function get_default_branch()
  for _, origin in ipairs { "origin/main", "origin/master" } do
    if vim.system({ "git", "rev-parse", "--verify", origin }, { text = true }):wait().code == 0 then return origin end
  end
  vim.notify("Unable to identify an origin branch", vim.log.levels.WARN)
end

return {
  {
    "NeogitOrg/neogit",
    cmd = "Neogit",
    -- stylua: ignore
    keys = {
      { "<leader>gN", function() vim.cmd.Neogit() end, desc = "Neogit" }, -- old <leader>gG; that key stays LazyVim's "Lazygit (cwd)"
      { "<S-Tab>", function() vim.cmd.Neogit() end, desc = "Neogit" },
      { "<leader>gn", function() vim.cmd.Neogit "commit" end, desc = "New Git commit" },
    },
    opts = {
      disable_builtin_notifications = true,
      disable_signs = true,
      mappings = { status = { ["<S-Tab>"] = "Close" } },
      integrations = { snacks = true, codediff = true },
      diff_viewer = "codediff",
    },
  },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    -- stylua: ignore
    keys = {
      { prefix, "", desc = "+ Diff View" },
      { prefix .. "<CR>", function() vim.cmd.CodeDiff() end, desc = "Open CodeDiff" },
      { prefix .. "h", function() vim.cmd.CodeDiff("history", "%") end, desc = "Open DiffView File History" },
      {
        prefix .. "H",
        function()
          local branch = get_default_branch()
          if branch then vim.cmd.CodeDiff("history", branch .. "..HEAD") end
        end,
        desc = "Open DiffView Branch History",
      },
      {
        prefix .. "o",
        function()
          local branch = get_default_branch()
          if branch then vim.cmd.CodeDiff(branch) end
        end,
        desc = "Open CodeDiff against origin",
      },
    },
    opts = {
      explorer = { view_mode = "tree" },
      diff = { hide_merge_artifacts = true },
      keymaps = {
        view = {
          next_hunk = "]C",
          prev_hunk = "[C",
          next_file = "]D",
          prev_file = "[D",
          diff_get = prefix .. "o",
          diff_put = prefix .. "p",
          accept_current = prefix .. "o",
        },
        conflict = {
          accept_incoming = prefix .. "t",
          accept_current = prefix .. "o",
          accept_both = prefix .. "a",
          discard = prefix .. "b",
          next_conflict = "]C",
          prev_conflict = "[C",
          diffget_incoming = prefix .. "T",
          diffget_current = prefix .. "O",
        },
      },
    },
  },
}
