local ih = require "kraxli.inlay_hints"

--- In-process fake LSP server that answers textDocument/inlayHint with the given hints.
local function fake_server(hints)
  return function(dispatchers)
    local closing = false
    return {
      request = function(method, params, callback)
        if method == "initialize" then
          callback(nil, { capabilities = { inlayHintProvider = true } })
        elseif method == "textDocument/inlayHint" then
          local r = params.range
          callback(nil, vim.tbl_filter(function(h) return h.position.line >= r.start.line and h.position.line <= r["end"].line end, hints))
        elseif method == "shutdown" then
          callback(nil, nil)
        end
        return true, 1
      end,
      notify = function(method)
        if method == "exit" then dispatchers.on_exit(0, 15) end
      end,
      is_closing = function() return closing end,
      terminate = function() closing = true end,
    }
  end
end

local function hint(line, col, text) return { position = { line = line, character = col }, label = text, textEdits = { { range = { start = { line = line, character = col }, ["end"] = { line = line, character = col } }, newText = text } } } end

local LINES = { "def area(width: float, height: float):", "    return width * height", "", "x = area(2.0, 3.0)" }
local HINTS = {
  hint(0, 37, " -> float"), -- after `)`
  hint(3, 1, ": float"),
  hint(3, 9, "width="),
  hint(3, 9, "width="), -- duplicate: inserted once
  hint(3, 14, "height="),
}

local function setup_buf()
  local buf = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_set_current_buf(buf)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, LINES)
  local id = vim.lsp.start({ name = "fake_hints", cmd = fake_server(HINTS), root_dir = vim.fn.getcwd() }, { bufnr = buf })
  vim.wait(2000, function() return #vim.lsp.get_clients { bufnr = buf, name = "fake_hints" } > 0 end)
  return buf, id
end

describe("inlay hints: insert into the buffer", function()
  before_each(function() T.stub(vim, "notify", function() end) end)
  it("current line only", function()
    local buf, id = setup_buf()
    vim.api.nvim_win_set_cursor(0, { 4, 0 })
    ih.insert_line()
    eq("x: float = area(width=2.0, height=3.0)", vim.api.nvim_buf_get_lines(buf, 3, 4, false)[1])
    eq(LINES[1], vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1]) -- other lines untouched
    vim.lsp.get_client_by_id(id):stop(true)
    vim.api.nvim_buf_delete(buf, { force = true })
  end)
  it("whole buffer", function()
    local buf, id = setup_buf()
    ih.insert_buffer()
    eq("def area(width: float, height: float) -> float:", vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1])
    eq("x: float = area(width=2.0, height=3.0)", vim.api.nvim_buf_get_lines(buf, 3, 4, false)[1])
    vim.lsp.get_client_by_id(id):stop(true)
    vim.api.nvim_buf_delete(buf, { force = true })
  end)
  it("no client: warns, changes nothing", function()
    local msg
    T.stub(vim, "notify", function(m) msg = m end)
    local buf = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "x = 1" })
    ih.insert_buffer()
    eq("x = 1", vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1])
    ok(msg and msg:find "No LSP client", msg)
    vim.api.nvim_buf_delete(buf, { force = true })
  end)
end)
