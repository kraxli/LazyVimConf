local g = require "kraxli.ai_guard"

local root = vim.fn.tempname()
for _, d in ipairs { "/proj/cr_ids", "/proj/sub" } do
  vim.fn.mkdir(root .. d, "p")
end
for _, f in ipairs { "/proj/cr_ids/a.txt", "/proj/sub/ids.txt", "/proj/sub/ok.py", "/proj/sub/x.key" } do
  vim.fn.writefile({ "x" }, root .. f)
end
local P = root .. "/proj"

describe("kraxli.ai_guard", function()
  it("blocks nothing without a list", function()
    vim.g.kraxli_ai_ignore = nil
    ok(not g.is_blocked(P .. "/sub/ids.txt"))
  end)

  it("matches names and directories anywhere", function()
    vim.g.kraxli_ai_ignore = { "ids.txt", "cr_ids/", "*.key" }
    ok(g.is_blocked(P .. "/sub/ids.txt"))
    ok(g.is_blocked(P .. "/cr_ids/a.txt"))
    ok(g.is_blocked(P .. "/cr_ids"))
    ok(g.is_blocked(P .. "/sub/x.key"))
    ok(not g.is_blocked(P .. "/sub/ok.py"))
    ok(not g.is_blocked(P .. "/sub"))
    ok(not g.is_blocked "oil:///x/cr_ids/")
  end)

  it("matches absolute paths and everything below them", function()
    vim.g.kraxli_ai_ignore = { P .. "/sub/" }
    ok(g.is_blocked(P .. "/sub/ok.py"))
    ok(g.is_blocked(P .. "/sub"))
    ok(not g.is_blocked(P .. "/cr_ids/a.txt"))
  end)

  it("checks buffers by name", function()
    vim.g.kraxli_ai_ignore = { "cr_ids/" }
    local buf = vim.fn.bufadd(P .. "/cr_ids/a.txt")
    ok(g.is_blocked_buf(buf))
    ok(not g.is_blocked_buf(vim.api.nvim_create_buf(false, true)))
  end)

  it("turns the list into Claude Code deny rules", function()
    vim.g.kraxli_ai_ignore = { "cr_ids/", "/abs/f" }
    local cmd = g.claude_cmd { "claude" }
    eq({ "claude", "--settings" }, { cmd[1], cmd[2] })
    local deny = vim.json.decode(cmd[3]).permissions.deny
    ok(vim.tbl_contains(deny, "Read(**/cr_ids/**)"))
    ok(vim.tbl_contains(deny, "Read(//abs/f)"))
    vim.g.kraxli_ai_ignore = {}
    eq({ "claude" }, g.claude_cmd { "claude" })
  end)
end)
