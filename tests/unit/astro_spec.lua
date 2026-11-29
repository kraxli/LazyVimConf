local A = require "kraxli.astro"

describe("astro compat (oil only)", function()
  it("exports only what oil.lua uses", function()
    eq({ "buffer", "cmd", "extend_tbl", "get_icon", "patch_func" }, (function()
      local k = vim.tbl_keys(A)
      table.sort(k)
      return k
    end)())
  end)
  it("extend_tbl deep-merges and accepts nils", function()
    eq({ a = 1, b = { c = 2, d = 3 } }, A.extend_tbl({ a = 1, b = { c = 1 } }, { b = { c = 2, d = 3 } }))
    eq({}, A.extend_tbl(nil, nil))
  end)
  it("patch_func passes orig and args, tolerates nil orig", function()
    local f = A.patch_func(function(x) return x * 2 end, function(orig, x) return orig(x) + 1 end)
    eq(7, f(3))
    eq("ok", A.patch_func(nil, function(orig) orig() return "ok" end)())
  end)
  it("cmd returns stdout or nil", function()
    eq("hi\n", A.cmd { "sh", "-c", "echo hi" })
    eq(nil, A.cmd { "sh", "-c", "exit 3" })
  end)
  it("buffer.wipe delegates to Snacks.bufdelete", function()
    local got
    _G.Snacks = { bufdelete = function(o) got = o end }
    A.buffer.wipe(6, true)
    _G.Snacks = nil
    eq({ buf = 6, force = true, wipe = true }, got)
  end)
  it("get_icon returns padded glyphs for the names oil uses", function()
    for _, n in ipairs { "DefaultFile", "FolderClosed" } do ok(#A.get_icon(n) > 0, n) end
    ok(A.get_icon("Selected", 2):match "  $")
  end)
end)
