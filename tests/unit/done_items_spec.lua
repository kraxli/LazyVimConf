local done = require "kraxli.done_items"

describe("done list items (italic, faded)", function()
  it("text_col: where the text of a done item starts", function()
    eq(6, done.text_col("- [x] done", "markdown"))
    eq(8, done.text_col("  * [X] nested", "markdown"))
    eq(7, done.text_col("1. [x] numbered", "text"))
    eq(7, done.text_col("+  [x] wide", "org"))
    eq(nil, done.text_col("- [ ] open", "markdown"))
    eq(nil, done.text_col("- [-] partial", "org"))
    eq(nil, done.text_col("- plain", "markdown"))
    eq(nil, done.text_col("- [x]", "markdown")) -- nothing to highlight
    eq(nil, done.text_col("* [x] headline", "org")) -- column 0 `*` is an org headline
    eq(8, done.text_col("  * [x] org item", "org"))
  end)
  it("org headlines with a done keyword: the text after the keyword", function()
    local is_done = function(w) return w == "DONE" or w == "CANCELLED" end
    eq(7, done.headline_col("* DONE finished", is_done))
    eq(9, done.headline_col("** DONE  [#A] two blanks :work:", is_done))
    eq(12, done.headline_col("* CANCELLED x", is_done))
    eq(nil, done.headline_col("* TODO open", is_done))
    eq(nil, done.headline_col("* DONE", is_done)) -- nothing after the keyword
    eq(nil, done.headline_col("* DONEish text", is_done))
    eq(nil, done.headline_col("  * DONE list item", is_done)) -- not a headline
  end)
  it("body of a done task: faded ranges skip blanks, bullets, checkboxes, drawers, planning keywords", function()
    eq({ { 8, 20 } }, done.body_ranges("CLOSED: [2026-12-16]"))
    eq({ { 4, 8 } }, done.body_ranges("  - item"))
    eq({ { 8, 16 } }, done.body_ranges("  - [x] done one"))
    eq({ { 5, 8 } }, done.body_ranges("  1. one"))
    eq({ { 2, 12 } }, done.body_ranges("  plain text"))
    eq({ { 9, 10 } }, done.body_ranges("  :KIND: x"))
    eq({}, done.body_ranges("  :END:"))
    eq({}, done.body_ranges("   "))
    eq({ { 13, 19 }, { 29, 34 } }, done.body_ranges("  SCHEDULED: <a b> DEADLINE: <c d>"))
    eq({ { 2, 12 } }, done.body_ranges("  NOTE: text")) -- not a planning keyword
  end)
  it("done_rows: body rows of done tasks up to the next headline", function()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      "* DONE task", "  CLOSED: [x]", "  - item", "** TODO child", "   text", "* DONE", "  body", "* TODO open", "  x",
    })
    local is_done = function(w) return w == "DONE" end
    local body, heads = done.done_rows(buf, 0, 8, is_done)
    eq({ [1] = true, [2] = true, [6] = true }, body)
    eq({ [0] = 7 }, heads)
    body = done.done_rows(buf, 2, 2, is_done) -- state from the headline above the visible part
    eq({ [2] = true }, body)
    vim.api.nvim_buf_delete(buf, { force = true })
  end)
  it("done keywords from todo_keywords", function()
    package.loaded["org.config"] = { opts = { todo_keywords = { "TODO NEXT | DONE(d) CANCELLED", "WAIT HOLD" } } }
    eq({ DONE = true, CANCELLED = true, HOLD = true }, done.config_done_keywords())
    package.loaded["org.config"] = nil
    eq({ DONE = true }, done.config_done_keywords())
  end)
  it("KraxliDoneItem: italic, fg between Normal fg and bg", function()
    vim.api.nvim_set_hl(0, "Normal", { fg = 0xffffff, bg = 0x000000 })
    done.setup()
    local hl = vim.api.nvim_get_hl(0, { name = done.hl })
    eq(true, hl.italic)
    eq(0x999999, hl.fg) -- 0.6 * 255 = 153
    local hh = vim.api.nvim_get_hl(0, { name = done.hl_headline })
    eq({ 0x999999, true, true }, { hh.fg, hh.italic, hh.nocombine })
    vim.o.background = "light" -- light: a bit darker (0.75)
    vim.api.nvim_set_hl(0, "Normal", { fg = 0x000000, bg = 0xffffff })
    vim.api.nvim_exec_autocmds("ColorScheme", {})
    eq(0x404040, vim.api.nvim_get_hl(0, { name = done.hl }).fg) -- 0.25 * 255 = 63.75
    vim.o.background = "dark"
  end)
end)
