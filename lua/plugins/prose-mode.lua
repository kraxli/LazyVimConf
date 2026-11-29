-- prose mode with vim-pencil (old prose_mode.lua)
local function set_prose_maps(on)
  if on then
    vim.keymap.set("n", "z+", "[s1z=", { buffer = true, desc = "Fix spelling with top correction" })
    vim.cmd "inoreabbrev <buffer> -- –"
    vim.cmd "inoreabbrev <buffer> --- —"
  else
    pcall(vim.keymap.del, "n", "z+", { buffer = true })
    pcall(vim.cmd, "iunabbrev <buffer> --")
    pcall(vim.cmd, "iunabbrev <buffer> ---")
  end
end

local function configure_prose_mode(new_state)
  if new_state == nil then
    vim.b.prose_mode = not vim.b.prose_mode
  else
    if vim.b.prose_mode == new_state then return end
    vim.b.prose_mode = new_state
  end
  if vim.b.prose_mode then
    vim.cmd.Pencil()
  else
    vim.cmd.NoPencil()
  end
  set_prose_maps(vim.b.prose_mode)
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
          and vim.bo[args.buf].buflisted
          and vim.fn.search([[\v(%^|[.!?]\_s+|\_^\-\s|\_^title\:\s|\n\n)%#]], "bcnw") ~= 0
        then
          vim.v.char = string.upper(vim.v.char)
        end
      end,
    })
  end,
}
