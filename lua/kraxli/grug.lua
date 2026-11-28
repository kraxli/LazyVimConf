--- Shared grug-far opener (old grug_far_open from grug-far.lua); used by grug-far, oil and neo-tree.
local M = {}
local default_opts = { instanceName = "main" }

---@param opts? table
---@param selection? "search"|"paths"
function M.open(opts, selection)
  local grug_far = require "grug-far"
  opts = vim.tbl_deep_extend("force", default_opts, opts or {})
  if selection then
    opts.prefills = opts.prefills or {}
    if selection == "search" then
      opts.prefills.search = grug_far.get_current_visual_selection(true)
    elseif selection == "paths" then
      opts.prefills.paths = grug_far.get_current_visual_selection_as_range_str(true)
    end
  end
  if not grug_far.has_instance(opts.instanceName) then
    grug_far.open(opts)
  else
    local inst = assert(grug_far.get_instance(opts.instanceName))
    if opts.prefills then inst:update_input_values(opts.prefills, false) end
    inst:open()
  end
end

---@param dir 1|-1
function M.jump(dir)
  local grug_far, name = require "grug-far", "main"
  if not grug_far.has_instance(name) then return end
  local inst = assert(grug_far.get_instance(name))
  for _ = 1, vim.v.count1 do
    if dir > 0 then
      inst:goto_next_match { wrap = true }
    else
      inst:goto_prev_match { wrap = true }
    end
  end
  inst:open_location()
end

return M
