-- quickfix: quicker.nvim (old quicker.lua). nvim-bqf (old bqf.lua) is dropped: its preview + fuzzy filter
-- are covered by the snacks quickfix picker (<leader>sq); its `-` / `|` split keys are kept below.

--- open the quickfix/loclist entry under the cursor in a split ("split") or vsplit ("vsplit")
---@param how "split"|"vsplit"
local function open_entry(how)
  local idx = vim.fn.line "."
  local is_loc = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].loclist == 1
  vim.cmd "wincmd p"
  vim.cmd(how)
  vim.cmd((is_loc and "ll " or "cc ") .. idx)
end

return {
  {
    "stevearc/quicker.nvim",
    ft = "qf", -- old: VeryLazy (~15 ms after startup); quicker refreshes an already open list on load
    -- stylua: ignore
    keys = {
      { "<leader>xq", function() require("quicker").toggle { focus = true } end, desc = "Toggle quickfix" },
      { "<leader>xl", function() require("quicker").toggle { focus = true, loclist = true } end, desc = "Toggle loclist" },
    },
    opts = {
      keys = {
        { ">", function() require("quicker").expand { before = 2, after = 2, add_to_existing = true } end, desc = "Expand quickfix context" },
        { "<", function() require("quicker").collapse() end, desc = "Collapse quickfix context" },
      },
    },
    init = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kraxli_qf_split", { clear = true }),
        pattern = "qf",
        desc = "Open quickfix entries in splits (old nvim-bqf func_map)",
        callback = function(ev)
          vim.keymap.set("n", "-", function() open_entry "split" end, { buffer = ev.buf, desc = "Open in split" })
          vim.keymap.set("n", "|", function() open_entry "vsplit" end, { buffer = ev.buf, desc = "Open in vsplit" })
        end,
      })
    end,
  },
}
