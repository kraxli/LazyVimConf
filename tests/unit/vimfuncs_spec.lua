require "kraxli.vimfuncs"
require "kraxli.commands"

describe("vimfuncs", function()
  it("Header_promote", function()
    T.scratch { "text", "# a" }
    vim.fn.Header_promote(1)
    eq("# text", vim.fn.getline(1))
    vim.fn.Header_promote(2)
    eq("## a", vim.fn.getline(2))
  end)
  it("Header_promote caps at 6", function()
    T.scratch { "###### a" }
    vim.fn.Header_promote(1)
    eq("###### a", vim.fn.getline(1))
  end)
  it("Header_demote", function()
    T.scratch { "## a", "# b" }
    vim.fn.Header_demote(1)
    eq("# a", vim.fn.getline(1))
    vim.fn.Header_demote(2)
    eq("b", vim.fn.getline(2))
  end)
  it("NumberedList numbers a range keeping indentation", function()
    T.scratch { "a", "  b", "c" }
    vim.cmd "silent 1,3call NumberedList()"
    -- NumberedList reads '< and '>
    vim.fn.setpos("'<", { 0, 1, 1, 0 })
    vim.fn.setpos("'>", { 0, 3, 1, 0 })
    T.scratch { "a", "  b", "c" }
    vim.fn.setpos("'<", { 0, 1, 1, 0 })
    vim.fn.setpos("'>", { 0, 3, 1, 0 })
    vim.cmd "call NumberedList()"
    eq({ "1. a", "  2. b", "3. c" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)
  it(":Number numbers a range", function()
    T.scratch { "x", "y", "z" }
    vim.cmd "silent 1,3Number"
    eq({ "1. x", "2. y", "3. z" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)
  it(":HeaderPromote exists and works", function()
    T.scratch { "t" }
    vim.cmd "HeaderPromote"
    eq("# t", vim.fn.getline(1))
  end)
end)
