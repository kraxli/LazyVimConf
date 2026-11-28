-- prose mode with vim-pencil (old prose_mode.lua)
local prose_keymaps = {
  n = { ["z+"] = { "[s1z=", desc = "Fix spelling with top correction" } },
  ia = { ["--"] = "–", ["---"] = "—" },
}

local function configure_prose_mode(new_state)
  if new_state == nil then
    vim.b.prose_mode = not vim.b.prose_mode
  else
    if vim.b.prose_mode == new_state then return end
    vim.b.prose_mode = new_state
  end
  local astro = require "kraxli.astro"
  if vim.b.prose_mode then
    vim.cmd.Pencil()
    astro.set_mappings(prose_keymaps, { buffer = true })
  else
    vim.cmd.NoPencil()
    local off = {}
    for mode, maps in pairs(prose_keymaps) do
      off[mode] = {}
      for lhs in pairs(maps) do
        off[mode][lhs] = false
      end
    end
    astro.set_mappings(off, { buffer = true })
  end
end

return {
  "preservim/vim-pencil",
  cmd = {
    "Pencil", "NoPencil", "PencilOff", "TogglePencil", "PencilToggle",
    "SoftPencil", "PencilSoft", "HardPencil", "PencilHard",
  },
  init = function()
    local cmd = vim.api.nvim_create_user_command
    cmd("ProseMode", function()
      configure_prose_mode(true)
      vim.notify "Prose mode enabled"
    end, { desc = "Enable prose mode" })
    cmd("ProseModeOff", function()
      configure_prose_mode(false)
      vim.notify "Prose mode disabled"
    end, { nargs = "?", complete = "buffer", desc = "Disable prose mode" })
    cmd("ProseModeToggle", function()
      configure_prose_mode()
      vim.notify("Prose mode " .. (vim.b.prose_mode and "enabled" or "disabled"))
    end, { nargs = "?", complete = "buffer", desc = "Toggle prose mode" })

    vim.api.nvim_create_autocmd("InsertCharPre", {
      group = vim.api.nvim_create_augroup("kraxli_prose_caps", { clear = true }),
      desc = "Auto-capitalisation in prose mode",
      callback = function(args)
        if
          vim.b.prose_mode
          and require("kraxli.astro").buffer.is_valid(args.buf)
          and vim.fn.search([[\v(%^|[.!?]\_s+|\_^\-\s|\_^title\:\s|\n\n)%#]], "bcnw") ~= 0
        then
          vim.v.char = string.upper(vim.v.char)
        end
      end,
    })
  end,
}
