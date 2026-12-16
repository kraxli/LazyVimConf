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
  it("KraxliDoneItem: italic, fg between Normal fg and bg", function()
    vim.api.nvim_set_hl(0, "Normal", { fg = 0xffffff, bg = 0x000000 })
    done.setup()
    local hl = vim.api.nvim_get_hl(0, { name = done.hl })
    eq(true, hl.italic)
    eq(0x999999, hl.fg) -- 0.6 * 255 = 153
    vim.o.background = "light" -- light: a bit darker (0.75)
    vim.api.nvim_set_hl(0, "Normal", { fg = 0x000000, bg = 0xffffff })
    vim.api.nvim_exec_autocmds("ColorScheme", {})
    eq(0x404040, vim.api.nvim_get_hl(0, { name = done.hl }).fg) -- 0.25 * 255 = 63.75
    vim.o.background = "dark"
  end)
end)
