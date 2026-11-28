-- run the OS-specific builders as Windows and as unix
local function with_os(is_win, fn)
  package.loaded["kraxli.os"] = { is_win = is_win, is_unix = not is_win, is_mac = false }
  package.loaded["kraxli.iron"] = nil
  package.loaded["kraxli.utils"] = nil
  local ok, err = pcall(fn)
  package.loaded["kraxli.os"] = nil
  package.loaded["kraxli.iron"] = nil
  package.loaded["kraxli.utils"] = nil
  if not ok then error(err, 0) end
end

describe("OS branches", function()
  it("iron sh / R commands", function()
    with_os(true, function()
      local I = require "kraxli.iron"
      eq({ "powershell" }, I.sh_command())
      eq("R.exe", I.r_command)
    end)
    with_os(false, function()
      local I = require "kraxli.iron"
      eq({ "zsh" }, I.sh_command()) -- regression: old code always chose powershell
      eq("R", I.r_command)
    end)
  end)
  it("iron visidata executable", function()
    for _, case in ipairs { { true, "vd.exe" }, { false, "vd" } } do
      with_os(case[1], function()
        local got
        package.loaded["kraxli.term"] = { open = function(cmd) got = cmd end }
        require("kraxli.iron").open_visidata("/tmp/x.parquet", "float")
        package.loaded["kraxli.term"] = nil
        eq(case[2], got[1])
      end)
    end
  end)
  it("utils._get_os", function()
    with_os(true, function() eq("win", require("kraxli.utils")._get_os()) end)
    with_os(false, function() eq("unix", require("kraxli.utils")._get_os()) end)
  end)
  it("overseer / json5 / blink / r specs pick per-OS values", function()
    local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h:h")
    for _, case in ipairs { { true, "powershell ./install.ps1", "lua" }, { false, "./install.sh", "prefer_rust" } } do
      with_os(case[1], function()
        local json5 = dofile(root .. "/lua/plugins/json5.lua")
        eq(case[2], json5.build)
        eq(not case[1], json5.enabled)
        local blink = dofile(root .. "/lua/plugins/blink.lua")
        local spec = vim.iter(blink):find(function(s) return s[1] == "saghen/blink.cmp" end)
        local opts = { sources = {} }
        spec.opts(nil, opts)
        eq(case[3], opts.fuzzy.implementation)
      end)
    end
  end)
end)
