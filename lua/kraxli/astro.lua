--- Remaining AstroNvim helper APIs, kept only for lua/plugins/oil.lua (ported 1:1 from the old oil.lua).
--- Everything else calls LazyVim / Snacks / bufferline / Neovim directly.
local M = {}

--- Merge tables (astrocore.extend_tbl)
---@param default? table
---@param opts? table
---@return table
function M.extend_tbl(default, opts) return vim.tbl_deep_extend("force", default or {}, opts or {}) end

--- Wrap `orig` with `override(orig, ...)` (astrocore.patch_func)
---@param orig? function
---@param override fun(orig: function, ...): any
---@return function
function M.patch_func(orig, override)
  orig = orig or function() end
  return function(...) return override(orig, ...) end
end

--- Run a command synchronously (astrocore.cmd): stdout on success, else nil
---@param cmd string|string[]
---@param show_error? boolean
---@return string?
function M.cmd(cmd, show_error)
  if type(cmd) == "string" then cmd = { cmd } end
  local ok, res = pcall(function() return vim.system(cmd, { text = true }):wait() end)
  if ok and res.code == 0 then return res.stdout end
  if show_error then
    local err = ok and (res.stderr ~= "" and res.stderr or res.stdout) or tostring(res)
    vim.notify(("Error running command %s\n%s"):format(table.concat(cmd, " "), err), vim.log.levels.ERROR)
  end
end

M.buffer = {}

--- astrocore.buffer.wipe
---@param bufnr integer
---@param force? boolean
function M.buffer.wipe(bufnr, force) Snacks.bufdelete({ buf = bufnr, force = force, wipe = true }) end

-- astroui.get_icon (AstroNvim glyphs, as UTF-8 byte escapes)
local icons = {
  DefaultFile = "\243\176\136\153",
  FolderClosed = "\238\151\191",
  FolderOpen = "\238\151\190",
  FoldOpened = "\239\145\188",
  FoldClosed = "\239\145\160",
  Selected = "\226\157\175",
  Clock = "\239\144\186",
}

---@param name string
---@param padding? integer
---@return string
function M.get_icon(name, padding) return (icons[name] or "") .. string.rep(" ", padding or 0) end

return M
