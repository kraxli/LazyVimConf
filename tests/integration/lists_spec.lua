T.boot()

--- Go to the end of line `lnum`, press <CR> in insert mode (with mappings), back to normal mode.
local function enter_at(lnum)
  vim.api.nvim_win_set_cursor(0, { lnum, 0 })
  vim.api.nvim_feedkeys(vim.keycode "A<CR><Esc>", "mtx", false)
  return vim.api.nvim_buf_get_lines(0, 0, -1, false)
end

describe("<CR> in lists like MS Word", function()
  it("markdown: new bullet, empty item outdents, then loses its bullet", function()
    T.file("w.md", { "- a", "  - b" })
    T.load "bullets.vim"
    vim.cmd "doautocmd FileType"
    eq({ "- a", "  - b", "  - " }, enter_at(2))
    eq({ "- a", "  - b", "- " }, enter_at(3))
    eq({ "- a", "  - b", "" }, enter_at(3))
  end)

  it("markdown: an empty checkbox item counts as empty", function()
    T.file("c.md", { "- [ ] a", "- [ ] " })
    T.load "bullets.vim"
    vim.cmd "doautocmd FileType"
    eq({ "- [ ] a", "" }, enter_at(2))
  end)

  it("org: new item, empty item outdents to its parent, then loses its bullet", function()
    T.file("w.org", { "* H", "- a", "  - b" })
    vim.wait(2000, function() return vim.fn.maparg("<CR>", "i", false, true).buffer == 1 end)
    eq({ "* H", "- a", "  - b", "  - " }, enter_at(3))
    -- to the parent's indent (0), not one shiftwidth back
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "* H", "- a", "      - " })
    eq({ "* H", "- a", "- " }, enter_at(3))
    eq({ "* H", "- a", "" }, enter_at(3))
  end)
end)
