-- lazy-loading of markdown-preview, obsidian, vim-abolish, org.nvim and quicker.nvim (speed fixes)
T.boot()
local function loaded(name)
  local p = require("lazy.core.config").plugins[name]
  return p ~= nil and p._.loaded ~= nil
end

describe("lazy loading", function()
  it("nothing of the five is loaded right after startup", function()
    for _, p in ipairs { "markdown-preview.nvim", "obsidian.nvim", "vim-abolish", "org.nvim", "quicker.nvim" } do
      eq(false, loaded(p), p)
    end
  end)

  it("markdown-preview: not on opening markdown, but its commands/keys load it", function()
    local buf = T.file("readme.md", { "# x" })
    eq(false, loaded "markdown-preview.nvim")
    ok(vim.api.nvim_buf_get_commands(buf, {}).Pv, ":Pv buffer command exists")
    ok(vim.fn.maparg("<leader>cp", "n") ~= "" or vim.fn.maparg("<leader>V", "n") ~= "", "preview keys exist")
    T.load "markdown-preview.nvim"
    eq(2, vim.fn.exists ":MarkdownPreviewToggle")
  end)

  it("obsidian: not for markdown outside the vault, but for notes inside it", function()
    T.file("outside.md", { "# x" })
    eq(false, loaded "obsidian.nvim")
    if vim.fn.isdirectory(vim.fn.expand(vim.g.dirPkd or "")) == 0 then skip "notes vault not present" end
    -- a new, never-written buffer inside the vault (nothing is saved)
    vim.cmd.edit(vim.fn.expand(vim.g.dirPkd) .. "/__kraxli_lazyload_probe_" .. os.time() .. ".md")
    vim.wait(1000, function() return loaded "obsidian.nvim" end)
    eq(true, loaded "obsidian.nvim")
    vim.cmd "bwipeout!"
  end)

  it("vim-abolish: loads on the first insert in a text filetype; corrections work", function()
    T.file("notes.md", { "" })
    eq(false, loaded "vim-abolish")
    vim.api.nvim_feedkeys(vim.keycode "ialos <Esc>", "tx", false)
    eq(true, loaded "vim-abolish")
    local text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
    ok(text:match "also" and not text:match "alos", text) -- corrected already in the insert that loaded it
  end)

  it("quicker: loads when the quickfix list opens", function()
    vim.fn.setqflist({ { filename = vim.fn.tempname(), lnum = 1, text = "x" } })
    vim.cmd "copen"
    vim.wait(500, function() return loaded "quicker.nvim" end)
    eq(true, loaded "quicker.nvim")
    ok(vim.o.quickfixtextfunc:match "quicker", vim.o.quickfixtextfunc)
    vim.cmd "cclose"
  end)

  it("org.nvim: key stubs exist before load; a .org file loads it", function()
    local d = vim.fn.maparg("<leader>oa", "n", false, true).desc
    ok(d and d:match "Agenda", tostring(d))
    eq(2, vim.fn.exists ":Org")
    T.file("todo.org", { "* TODO x" })
    vim.wait(1000, function() return loaded "org.nvim" end)
    eq(true, loaded "org.nvim")
  end)
end)
