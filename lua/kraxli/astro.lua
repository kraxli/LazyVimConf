--- Compat layer: the AstroNvim helper APIs the old config used, reimplemented on
--- LazyVim / Snacks / bufferline / plain Neovim. Same names and argument order.
--- Prefer direct LazyVim/Snacks calls in new code.
local M = {}

--- Merge tables (astrocore.extend_tbl)
---@param default? table
---@param opts? table
---@return table
function M.extend_tbl(default, opts) return vim.tbl_deep_extend("force", default or {}, opts or {}) end

--- Append unique items of `src` to `dst` (astrocore.list_insert_unique)
---@param dst? any[]
---@param src any[]
---@return any[]
function M.list_insert_unique(dst, src)
  dst = dst or {}
  for _, v in ipairs(src or {}) do
    if not vim.tbl_contains(dst, v) then table.insert(dst, v) end
  end
  return dst
end

--- Wrap `orig` with `override(orig, ...)` (astrocore.patch_func)
---@param orig? function
---@param override fun(orig: function, ...): any
---@return function
function M.patch_func(orig, override)
  orig = orig or function() end
  return function(...) return override(orig, ...) end
end

--- Run a command synchronously (astrocore.cmd)
---@param cmd string|string[]
---@param show_error? boolean
---@return string? stdout
function M.cmd(cmd, show_error)
  if type(cmd) == "string" then cmd = { cmd } end
  local ok, res = pcall(function() return vim.system(cmd, { text = true }):wait() end)
  if ok and res.code == 0 then return res.stdout end
  if show_error then
    local err = ok and (res.stderr ~= "" and res.stderr or res.stdout) or tostring(res)
    vim.notify(("Error running command %s\n%s"):format(table.concat(cmd, " "), err), vim.log.levels.ERROR)
  end
end

--- Open a file and run `fn(file)` (astrocore.with_file)
---@param path string
---@param mode? string
---@param fn fun(file: file*)
---@param on_fail? fun(err: any)
function M.with_file(path, mode, fn, on_fail)
  local file, err = io.open(path, mode or "r")
  if not file then
    if on_fail then on_fail(err) end
    return
  end
  local ok, perr = pcall(fn, file)
  file:close()
  if not ok and on_fail then on_fail(perr) end
end

--- Set a table of mappings (astrocore.set_mappings).
--- `{ mode = { lhs = rhs | { rhs, desc = ..., ... } | false } }`, mode `ia` = insert abbreviation.
---@param map_table table<string, table<string, any>>
---@param base? table
function M.set_mappings(map_table, base)
  base = base or {}
  for mode, maps in pairs(map_table) do
    for lhs, spec in pairs(maps) do
      if mode == "ia" then
        local rhs = type(spec) == "table" and spec[1] or spec
        if spec == false then
          pcall(vim.cmd, ("iunabbrev %s %s"):format(base.buffer and "<buffer>" or "", lhs))
        else
          vim.cmd(("inoreabbrev %s %s %s"):format(base.buffer and "<buffer>" or "", lhs, rhs))
        end
      elseif spec == false then
        pcall(vim.keymap.del, mode, lhs, { buffer = base.buffer })
      else
        local rhs, opts
        if type(spec) == "table" then
          rhs = spec[1]
          opts = vim.tbl_extend("force", base, spec)
          opts[1] = nil
        else
          rhs, opts = spec, vim.deepcopy(base)
        end
        if rhs then vim.keymap.set(mode, lhs, rhs, opts) end
      end
    end
  end
end

--- astrocore.on_load
---@param plugins string|string[]
---@param fn fun(name: string)
function M.on_load(plugins, fn)
  for _, p in ipairs(type(plugins) == "table" and plugins or { plugins }) do
    LazyVim.on_load(p, fn)
  end
end

--- astrocore.is_available
---@param name string
---@return boolean
function M.is_available(name) return LazyVim.has(name) end

--- astrocore.notify
---@param msg string
---@param level? integer
---@param opts? table
function M.notify(msg, level, opts)
  vim.schedule(function() vim.notify(msg, level, vim.tbl_extend("keep", opts or {}, { title = "Neovim" })) end)
end

--- astrocore.toggle_term_cmd
---@param opts string|{cmd?: string, direction?: string, size?: number, count?: integer}
function M.toggle_term_cmd(opts)
  if type(opts) == "string" then opts = { cmd = opts } end
  return require("kraxli.term").toggle(opts.cmd, opts)
end

-- astrocore.buffer -----------------------------------------------------------
M.buffer = {}

---@param bufnr? integer
---@return boolean
function M.buffer.is_valid(bufnr)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  return vim.api.nvim_buf_is_valid(bufnr) and vim.bo[bufnr].buflisted
end

---@param bufnr? integer
---@return boolean
function M.buffer.has_filetype(bufnr)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  return vim.bo[bufnr].filetype ~= ""
end

---@param bufnr? integer
---@return boolean
function M.buffer.is_large(bufnr)
  bufnr = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  return vim.bo[bufnr].filetype == "bigfile" or vim.b[bufnr].bigfile == true
end

---@param n integer
function M.buffer.nav(n) require("bufferline").cycle(n) end

---@param n integer
function M.buffer.move(n) require("bufferline").move(n) end

---@param bufnr? integer
---@param force? boolean
function M.buffer.close(bufnr, force) Snacks.bufdelete({ buf = bufnr or 0, force = force }) end

---@param bufnr integer
---@param force? boolean
function M.buffer.wipe(bufnr, force) Snacks.bufdelete({ buf = bufnr, force = force, wipe = true }) end

function M.buffer.close_left() vim.cmd.BufferLineCloseLeft() end
function M.buffer.close_right() vim.cmd.BufferLineCloseRight() end

-- astroui --------------------------------------------------------------------
local icons = {
  DefaultFile = "\243\176\136\153",
  FolderClosed = "\238\151\191",
  FolderOpen = "\238\151\190",
  FoldOpened = "\239\145\188",
  FoldClosed = "\239\145\160",
  Selected = "\226\157\175",
  Clock = "\239\144\186",
}

--- astroui.get_icon
---@param name string
---@param padding? integer
---@return string
function M.get_icon(name, padding)
  local icon = icons[name] or ""
  return icon .. string.rep(" ", padding or 0)
end

--- astroui.get_hlgroup: fg/bg/sp as "#rrggbb"
---@param name string
---@return table
function M.get_hlgroup(name)
  local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
  for _, k in ipairs { "fg", "bg", "sp" } do
    if type(hl[k]) == "number" then hl[k] = ("#%06x"):format(hl[k]) end
  end
  return hl
end

return M
