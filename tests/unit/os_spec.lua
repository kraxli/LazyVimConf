local function load_with(features)
  package.loaded["kraxli.os"] = nil
  stub(vim.fn, "has", function(f) return features[f] or 0 end)
  local m = require "kraxli.os"
  package.loaded["kraxli.os"] = nil
  return m
end

describe("kraxli.os", function()
  it("win64", function()
    local m = load_with { win64 = 1 }
    eq(true, m.is_win)
    eq(false, m.is_unix)
  end)
  it("win32", function() eq(true, load_with({ win32 = 1 }).is_win) end)
  it("unix", function()
    local m = load_with { unix = 1 }
    eq(true, m.is_unix)
    eq(false, m.is_win)
    eq(false, m.is_mac)
  end)
  it("mac", function()
    local m = load_with { mac = 1, unix = 1 }
    eq(true, m.is_mac)
    eq(true, m.is_unix)
  end)
  it("no bare vim.fn.has(win/unix/mac) outside kraxli/os.lua (truthiness bug)", function()
    local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h:h")
    local offenders = {}
    for _, f in ipairs(vim.fn.globpath(root, "lua/**/*.lua", false, true)) do
      if not f:match "kraxli/os%.lua$" then
        for i, line in ipairs(vim.fn.readfile(f)) do
          if not line:match "^%s*%-%-" and line:match "has%s*%(?%s*[\"'](%a+)" then
            local feat = line:match "has%s*%(?%s*[\"']([%w%-%.]+)"
            if feat and (feat:match "^win" or feat == "unix" or feat:match "^mac") then
              table.insert(offenders, f:sub(#root + 2) .. ":" .. i)
            end
          end
        end
      end
    end
    eq({}, offenders)
  end)
end)
