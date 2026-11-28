-- Minimal test harness (no plugin dependency): describe / it / eq / ok / stub / skip.
local H = { failures = 0, passes = 0, skips = 0, stubs = {}, before = {}, prefix = {} }
_G.T = H

function H.describe(name, fn)
  table.insert(H.prefix, name)
  local saved = #H.before
  fn()
  for i = #H.before, saved + 1, -1 do H.before[i] = nil end
  table.remove(H.prefix)
end

function H.before_each(fn) table.insert(H.before, fn) end

local function restore()
  for i = #H.stubs, 1, -1 do
    local s = H.stubs[i]
    s.tbl[s.key] = s.orig
  end
  H.stubs = {}
end

function H.stub(tbl, key, fn)
  table.insert(H.stubs, { tbl = tbl, key = key, orig = tbl[key] })
  tbl[key] = fn
end

local Skip = {}
function H.skip(msg) error(setmetatable({ msg = msg }, Skip), 0) end

function H.it(name, fn)
  local full = table.concat(H.prefix, " > ") .. " > " .. name
  local ok, err = pcall(function()
    for _, b in ipairs(H.before) do b() end
    fn()
  end)
  restore()
  if ok then
    H.passes = H.passes + 1
  elseif type(err) == "table" and getmetatable(err) == Skip then
    H.skips = H.skips + 1
    io.stdout:write("SKIP " .. full .. ": " .. err.msg .. "\n")
  else
    H.failures = H.failures + 1
    io.stdout:write("FAIL " .. full .. "\n     " .. tostring(err):gsub("\n", "\n     ") .. "\n")
  end
end

function H.eq(expected, actual, msg)
  if not vim.deep_equal(expected, actual) then
    error(("%sexpected: %s\n  actual: %s"):format(msg and (msg .. "\n") or "", vim.inspect(expected), vim.inspect(actual)), 2)
  end
end

function H.ok(cond, msg)
  if not cond then error(msg or "assertion failed", 2) end
end

function H.scratch(lines, ft)
  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_set_current_buf(buf)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines or {})
  if ft then vim.bo[buf].filetype = ft end
  return buf
end

--- full config: fire UIEnter so lazy.nvim emits VeryLazy (config.keymaps/autocmds load), then wait
function H.boot()
  if not package.loaded["config.keymaps"] then
    vim.cmd "doautocmd UIEnter"
    vim.wait(8000, function() return package.loaded["config.keymaps"] ~= nil and package.loaded["config.autocmds"] ~= nil end, 50)
    vim.wait(200)
  end
end

--- load lazy plugins by name
function H.load(...) require("lazy").load { plugins = { ... } } end

--- buffer with a real file of the given filetype (triggers FileType autocmds)
function H.file(name, lines)
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  local path = dir .. "/" .. name
  vim.fn.writefile(lines or { "" }, path)
  vim.cmd.edit(path)
  return vim.api.nvim_get_current_buf(), path
end

function H.finish(name)
  io.stdout:write(("%s: %d passed, %d failed, %d skipped\n"):format(name or "suite", H.passes, H.failures, H.skips))
  io.stdout:flush()
  vim.cmd(H.failures == 0 and "qa!" or "cq!")
end

describe, it, eq, ok, stub, before_each, skip = H.describe, H.it, H.eq, H.ok, H.stub, H.before_each, H.skip
return H
