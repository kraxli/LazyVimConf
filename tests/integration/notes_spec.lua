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
      ["<leader>zT"] = "today",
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
    eq("KraxliCalendarAction", vim.g.calendar_action)
  end)
end)
