local W = require "kraxli.whichkey"
local keys = { scroll_down = "<C-D>", scroll_up = "<C-U>" }
local items = { { desc = "Buffers", raw_key = "b" }, { desc = "Buffers (all)", raw_key = "B" }, { desc = "Find Config File", raw_key = "c" } }
local popup = { "", "  b ➜ Buffers", "  B ➜ Buffers (all)", "  c ➜ Find Config File", "" }

local function state(node_keys, real)
  return { node = { keys = node_keys, find = function(_, k) return real and real[k] or nil end } }
end
local function with_popup(lines, fn)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  package.loaded["which-key.view"] = { view = { buf = buf, valid = function() return true end } }
  local ok, err = pcall(fn)
  package.loaded["which-key.view"] = nil
  if not ok then error(err, 0) end
end

describe("which-key popup cursor", function()
  before_each(function() W.sel, W.node_keys, W.items = 0, nil, nil end)

  it("move wraps in both directions", function()
    eq(1, W.move(0, 3, "next"))
    eq(3, W.move(0, 3, "prev"))
    eq(1, W.move(3, 3, "next"))
    eq(3, W.move(1, 3, "prev"))
    eq(0, W.move(0, 0, "next"))
  end)

  it("topline keeps the selection visible above the footer, with one line of context", function()
    -- 10 usable rows (window 11 - footer 1), 40 buffer lines
    eq(1, W.topline(1, 5, 10, 40, 1)) -- already visible
    eq(2, W.topline(1, 10, 10, 40, 1)) -- at the bottom edge: scroll one line early (context)
    eq(11, W.topline(1, 19, 10, 40, 1)) -- jump far down
    eq(31, W.topline(1, 40, 10, 40, 1)) -- last line: clamp so the buffer end is at the bottom
    eq(19, W.topline(25, 20, 10, 40, 1)) -- moving up: keep one line above
    eq(1, W.topline(5, 1, 10, 40, 1)) -- first line
  end)

  it("line_of maps entries to popup lines; multi-column layouts give nil", function()
    eq(2, W.line_of(popup, items, 1))
    eq(4, W.line_of(popup, items, 3))
    eq(nil, W.line_of({ "  b ➜ Buffers   B ➜ Buffers (all)", "  c ➜ Find Config File" }, items, 2))
  end)

  it("Down/<C-j>/Up/<C-k> move the cursor, <CR>/<Right>/<C-l> run the selected entry", function()
    W.items = items
    with_popup(popup, function()
      local st = state "<Space>f"
      eq({ "move", nil }, { W.handle("<Down>", st, keys) })
      eq(1, W.sel)
      W.handle("<C-J>", st, keys)
      W.handle("<NL>", st, keys)
      eq(3, W.sel)
      W.handle("<Up>", st, keys)
      eq(2, W.sel)
      eq({ nil, "B" }, { W.handle("<CR>", st, keys) })
      eq({ nil, "B" }, { W.handle("<C-L>", st, keys) })
      W.handle("<C-K>", st, keys)
      W.handle("<C-K>", st, keys)
      eq(3, W.sel) -- wrapped to the last entry
    end)
  end)

  it("Left/<C-h> go back, other keys pass through", function()
    W.items = items
    with_popup(popup, function()
      eq({ nil, "<BS>" }, { W.handle("<Left>", state "<Space>f", keys) })
      eq({ nil, "<BS>" }, { W.handle("<C-H>", state "<Space>f", keys) })
      eq({ nil, "f" }, { W.handle("f", state "<Space>f", keys) })
    end)
  end)

  it("visual / select mode: plain arrows move the text cursor, <C-h>/<C-j> still navigate", function()
    W.items = items
    with_popup(popup, function()
      for _, m in ipairs { "x", "s" } do
        local st = state "<Space>f"
        st.mode = { mode = m }
        for _, k in ipairs { "<Left>", "<Right>", "<Up>", "<Down>" } do eq({ nil, k }, { W.handle(k, st, keys) }) end
        eq({ nil, "<BS>" }, { W.handle("<C-H>", st, keys) })
        eq({ "move", nil }, { W.handle("<C-J>", st, keys) })
      end
    end)
  end)

  it("real mappings win, except the run keys while something is selected", function()
    W.items = items
    with_popup(popup, function()
      local st = state("<Space>", { ["<Down>"] = {}, ["<CR>"] = {} })
      eq({ nil, "<Down>" }, { W.handle("<Down>", st, keys) }) -- real <leader><Down>
      eq({ nil, "<CR>" }, { W.handle("<CR>", st, keys) }) -- no selection: real <leader><CR>
      W.sel = 2
      eq({ nil, "B" }, { W.handle("<CR>", st, keys) }) -- selection wins
    end)
  end)

  it("a new level resets the cursor; without a drawn single-column popup the keys scroll", function()
    W.items = items
    with_popup(popup, function()
      W.handle("<Down>", state "<Space>f", keys)
      eq(1, W.sel)
      W.handle("x", state "<Space>g", keys)
      eq(0, W.sel)
    end)
    W.items = nil
    eq({ nil, "<C-D>" }, { W.handle("<Down>", state "<Space>", keys) })
    eq({ nil, "<C-U>" }, { W.handle("<Up>", state "<Space>", keys) })
  end)
end)
