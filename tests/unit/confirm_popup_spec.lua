describe("confirm_popup", function()
  local C
  before_each(function()
    package.loaded["kraxli.confirm_popup"] = nil
  end)
  it("headless: confirm falls back to the original vim.fn.confirm", function()
    local orig_called
    stub(vim.fn, "confirm", function(msg) orig_called = msg return 2 end)
    C = require "kraxli.confirm_popup" -- captures the stubbed original
    eq(2, C.confirm("Save?", "&Yes\n&No", 1))
    eq("Save?", orig_called)
  end)
  it("setup replaces vim.fn.confirm", function()
    local orig = vim.fn.confirm
    C = require "kraxli.confirm_popup"
    C.setup()
    eq(C.confirm, vim.fn.confirm)
    vim.fn.confirm = orig
  end)
  it("quit_all: cancel writes nothing and does not quit", function()
    C = require "kraxli.confirm_popup"
    local cmds = {}
    vim.cmd.edit(vim.fn.tempname() .. ".txt")
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "changed" })
    stub(C, "confirm", function() return 3 end)
    stub(vim, "cmd", setmetatable({ write = function() table.insert(cmds, "write") end }, {
      __call = function(_, c) table.insert(cmds, c) end,
    }))
    C.quit_all()
    eq({}, cmds)
  end)
  it("quit_all: yes writes and quits", function()
    C = require "kraxli.confirm_popup"
    local cmds = {}
    vim.cmd.edit(vim.fn.tempname() .. ".txt")
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "changed" })
    stub(C, "confirm", function() return 1 end)
    stub(vim, "cmd", setmetatable({ write = function() table.insert(cmds, "write") end }, {
      __call = function(_, c) table.insert(cmds, c) end,
    }))
    C.quit_all()
    eq("write", cmds[1])
    eq("qall!", cmds[#cmds])
  end)
end)
