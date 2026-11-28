-- static checks: keymap/command placement rules and "not ported" plugins
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":h:h:h")
local function lines(rel) return vim.fn.readfile(root .. "/" .. rel) end

describe("layout", function()
  it("global files reference no plugins", function()
    local offenders = {}
    for _, rel in ipairs { "lua/config/keymaps.lua", "lua/config/autocmds.lua", "lua/kraxli/commands.lua" } do
      for i, l in ipairs(lines(rel)) do
        if not l:match "^%s*%-%-" then
          local req = l:match "require%s*%(?%s*[\"']([%w%._%-]+)[\"']"
          local bad = l:match "Snacks%." or l:match "<Plug>"
            or (req and not (req:match "^kraxli" or req:match "^lazyvim" or req == "lazy" or req == "user.settings"))
          if bad then table.insert(offenders, rel .. ":" .. i .. ": " .. vim.trim(l)) end
        end
      end
    end
    eq({}, offenders)
  end)
  it("no plugin from the not-ported list is configured", function()
    local banned = { "vim%-slime", "neorg", "avante", "codecompanion", "LivePreview", "wakatime", "neo%-img", "codeium", "minuet", "nvim%-orgmode/orgmode", "none%-ls", "LuaSnip\"" }
    local offenders = {}
    for _, f in ipairs(vim.fn.globpath(root, "lua/plugins/*.lua", false, true)) do
      for i, l in ipairs(vim.fn.readfile(f)) do
        if not l:match "^%s*%-%-" then
          for _, b in ipairs(banned) do
            if l:match(b) and not l:match "enabled%s*=%s*false" then table.insert(offenders, vim.fn.fnamemodify(f, ":t") .. ":" .. i .. ": " .. vim.trim(l)) end
          end
        end
      end
    end
    eq({}, offenders)
  end)
end)
