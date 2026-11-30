--- Markdown text helpers, ported 1:1 from the old Vimscript functions in raw.lua
--- (Header_promote, Header_demote, NumberedList) and the `:Number` substitute command.
--- Callers: :HeaderPromote / :HeaderDemote / :Number (kraxli/commands.lua), <leader>zh / <leader>zH (text files).
local M = {}

local MAX = 6 -- deepest header level

---@param lnum? integer
---@return integer, string
local function get(lnum)
  lnum = lnum or vim.fn.line "."
  return lnum, vim.fn.getline(lnum)
end

local function set(lnum, text) vim.fn.setline(lnum, text) end

--- Length of the leading `\s*#*` run (as in the old function, leading whitespace counts too).
local function lead_len(line) return #line:match "^%s*#*" end

--- Header promote: `text` → `# text`, `# a` → `## a` (by [count] levels, at most `######`).
---@param lnum? integer line number (default: cursor line)
function M.header_promote(lnum)
  local line
  lnum, line = get(lnum)
  local hashes = ("#"):rep(math.min(vim.v.count1 + lead_len(line), MAX))
  local indent, h, sep = line:match "^(%s*)(#+)(%s)"
  if h and #h <= MAX then -- already a header
    if #h < MAX and sep == " " then set(lnum, indent .. hashes .. line:sub(#indent + #h + 1)) end
    return
  end
  if line:match "^%s*[^#]" then
    local ind, rest = line:match "^(%s*)(.*)$"
    set(lnum, ind .. hashes .. " " .. rest)
  end
end

--- Header demote: `## a` → `# a`, `# a` → `a` (by [count] levels; drops indentation of deeper headers).
---@param lnum? integer line number (default: cursor line)
function M.header_demote(lnum)
  local line
  lnum, line = get(lnum)
  local sub = vim.v.count > 0 and vim.v.count or 1
  local num = lead_len(line)
  local new = num >= sub and num - sub or MAX
  local _, h, sep = line:match "^(%s*)(#+)(%s)"
  if h and #h >= 2 and #h <= MAX then
    if sep == " " then set(lnum, ("#"):rep(new) .. line:sub(#line:match "^%s*#+" + 1)) end
    return
  end
  if h and #h == 1 and sep == " " then
    local indent = line:match "^(%s*)"
    set(lnum, indent .. line:sub(#indent + 3))
  end
end

--- Number lines: insert `1<style> `, `2<style> `, … after each line's indentation.
---@param line1? integer first line (default: start of the last visual selection, '<)
---@param line2? integer last line (default: end of the last visual selection, '>)
---@param style? string separator after the number (default ".")
function M.numbered_list(line1, line2, style)
  line1 = line1 or vim.fn.getpos("'<")[2]
  line2 = line2 or vim.fn.getpos("'>")[2]
  style = style or "."
  for num = line1, line2 do
    local line = vim.fn.getline(num)
    local indent = line:match "^%s*"
    set(num, indent .. (num - line1 + 1) .. style .. " " .. line:sub(#indent + 1))
  end
end

return M
