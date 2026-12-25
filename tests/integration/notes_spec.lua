-- obsidian.nvim in a throwaway vault (never the real notes home)
T.boot()
local V = vim.fn.tempname()
for _, d in ipairs { "daily", "weekly", "templates", "img" } do
  vim.fn.mkdir(V .. "/" .. d, "p")
end
vim.fn.writefile({ "---", "title: {{title}}", "date: {{date}}", "uuid: {{uuid}}", "---" }, V .. "/templates/telekasten_base.md")
vim.g.dirPkd = V
T.load "obsidian.nvim"

describe("obsidian.nvim configured like telekasten", function()
  it("workspace, picker, no frontmatter/ui, no legacy commands", function()
    eq(vim.fn.resolve(V), vim.fn.resolve(tostring(Obsidian.dir)))
    eq("snacks.picker", Obsidian.opts.picker.name)
    eq(false, Obsidian.opts.frontmatter.enabled)
    eq(false, Obsidian.opts.ui.enabled)
    eq(nil, vim.api.nvim_get_commands({}).ObsidianToday)
    ok(vim.api.nvim_get_commands({}).Tk)
  end)
  it("new note: uuid-title filename + telekasten template", function()
    stub(vim, "notify", function() end)
    local path
    require("obsidian.actions").new("my title", function(note) path = tostring(note.path) end)
    vim.wait(2000, function() return path ~= nil and vim.fn.filereadable(path) == 1 end)
    eq(V .. "/" .. os.date "%Y%m%d" .. "-my title.md", vim.fs.normalize(path))
    eq({ "---", "title: my title", "date: " .. os.date "%Y-%m-%d", "uuid: " .. os.date "%Y%m%d", "---" }, vim.fn.readfile(path))
  end)
  it("daily note: daily/YYYY-MM-DD.md, blank (no template, no frontmatter)", function()
    stub(vim, "notify", function() end)
    vim.cmd "Obsidian today"
    local p = V .. "/daily/" .. os.date "%Y-%m-%d" .. ".md"
    vim.wait(2000, function() return vim.fn.filereadable(p) == 1 end)
    eq("", vim.trim(table.concat(vim.fn.readfile(p), "\n")))
  end)
  it("existing notes are not rewritten with frontmatter", function()
    local p = V .. "/plain.md"
    vim.fn.writefile({ "# Plain", "", "text [[daily/2025-01-05]]" }, p)
    vim.cmd.edit(p)
    vim.cmd "silent write"
    eq({ "# Plain", "", "text [[daily/2025-01-05]]" }, vim.fn.readfile(p))
  end)
  it("telekasten keys on obsidian", function()
    for lhs, pat in pairs {
      ["<leader>zff"] = "Find note",
      ["<leader>zfd"] = "daily",
      ["<leader>zT"] = "Mark task",
      ["<leader>zW"] = "this week",
      ["<leader>zn"] = "New note",
      ["<leader>zB"] = "back links",
      ["<leader>zz"] = "Panel",
      ["<leader>zc"] = "calendar",
      ["<c-space>"] = "checkbox",
    } do
      local d = vim.fn.maparg(lhs, "n", false, true).desc
      ok(d and d:match(pat), lhs .. ": " .. tostring(d))
    end
    eq("v:lua.require'kraxli.notes'.calendar_action", vim.g.calendar_action)
  end)
  it("calendar-vim callbacks reach the Lua functions (calendar.vim's own call syntax, stubbed)", function()
    local notes = require "kraxli.notes"
    local orig_a, orig_s = notes.calendar_action, notes.calendar_sign
    local got
    notes.calendar_action = function(...) got = { ... } end
    notes.calendar_sign = function(d) return d == 7 and 1 or 0 end
    local ok_, err = pcall(function()
      vim.cmd("call " .. vim.g.calendar_action .. "(7, 3, 2026, 10, 'V')")
      eq({ 7, 3, 2026, 10, "V" }, got)
      vim.cmd("let g:kraxli_cal_sign = " .. vim.g.calendar_sign .. "(7, 3, 2026)")
      eq(1, vim.g.kraxli_cal_sign)
      eq(0, vim.fn.exists "*KraxliCalendarAction")
    end)
    notes.calendar_action, notes.calendar_sign = orig_a, orig_s
    assert(ok_, err)
  end)
end)
