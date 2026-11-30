require "kraxli.commands"
local md = require "kraxli.markdown"

--- run f with a [count] (v:count / v:count1 are only set by a mapping run with a count)
local function with_count(count, f)
  _G.__kraxli_md_test = f
  vim.keymap.set("n", "<F12>", "<cmd>lua __kraxli_md_test()<CR>")
  vim.api.nvim_feedkeys((count > 0 and tostring(count) or "") .. vim.keycode "<F12>", "x", false)
  _G.__kraxli_md_test = function() end
  vim.api.nvim_feedkeys(vim.keycode "<F12>", "x", false) -- reset v:count for the next test
  vim.keymap.del("n", "<F12>")
end

describe("markdown helpers (ported Vimscript)", function()
  it("no Vimscript functions are defined any more", function()
    for _, f in ipairs { "Header_promote", "Header_demote", "NumberedList" } do
      eq(0, vim.fn.exists("*" .. f), f)
    end
  end)
  it("header_promote", function()
    T.scratch { "text", "# a", "  # b", "#foo", "" }
    md.header_promote(1)
    eq("# text", vim.fn.getline(1))
    md.header_promote(2)
    eq("## a", vim.fn.getline(2))
    md.header_promote(3) -- old quirk kept: leading whitespace counts as a level
    eq("  #### b", vim.fn.getline(3))
    md.header_promote(4)
    eq("#foo", vim.fn.getline(4))
    md.header_promote(5)
    eq("", vim.fn.getline(5))
  end)
  it("header_promote caps at 6 and honours [count]", function()
    T.scratch { "###### a", "b" }
    md.header_promote(1)
    eq("###### a", vim.fn.getline(1))
    vim.fn.cursor(2, 1)
    with_count(3, function() md.header_promote() end)
    eq("### b", vim.fn.getline(2))
  end)
  it("header_demote", function()
    T.scratch { "## a", "# b", "#### c", "plain" }
    md.header_demote(1)
    eq("# a", vim.fn.getline(1))
    md.header_demote(2)
    eq("b", vim.fn.getline(2))
    vim.fn.cursor(3, 1)
    with_count(2, function() md.header_demote() end)
    eq("## c", vim.fn.getline(3))
    md.header_demote(4)
    eq("plain", vim.fn.getline(4))
  end)
  it("numbered_list: range or the last visual selection, keeping indentation", function()
    T.scratch { "a", "  b", "c" }
    md.numbered_list(1, 3)
    eq({ "1. a", "  2. b", "3. c" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
    T.scratch { "a", "b", "c" }
    vim.fn.setpos("'<", { 0, 2, 1, 0 })
    vim.fn.setpos("'>", { 0, 3, 1, 0 })
    md.numbered_list(nil, nil, ")")
    eq({ "a", "1) b", "2) c" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)
  it(":Number numbers a range (whole buffer by default)", function()
    T.scratch { "x", "  y", "z" }
    vim.cmd "silent 2,3Number"
    eq({ "x", "  1. y", "2. z" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
    T.scratch { "x", "y" }
    vim.cmd "Number"
    eq({ "1. x", "2. y" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)
  it(":HeaderPromote / :HeaderDemote", function()
    T.scratch { "t" }
    vim.cmd "HeaderPromote"
    eq("# t", vim.fn.getline(1))
    vim.cmd "HeaderDemote"
    eq("t", vim.fn.getline(1))
  end)
end)
