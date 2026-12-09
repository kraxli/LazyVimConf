local U = require "kraxli.utils"

describe("utils", function()
  it("exports every ported function", function()
    for _, name in ipairs {
      "create_undo", "copy_relative_path", "copy_absolute_path", "show_absolute_path", "copy_dir", "pandoc2",
      "show_backlinks", "create_toggle_term", "visual_send_by_paste_to_ipython", "send_visual_lines_to_ipython_v2",
      "send_visual_lines_to_ipython", "quick_notification", "vim_opt_toggle", "async_run", "toggle_qf",
      "get_visual_selection", "get_visual_range", "get_visual_lines", "rm_trailing_spaces", "execute", "google",
      "sys_app_open", "openExplorer", "cacheClean", "better_search", "insert_list_bullet", "reset_cursor_pos",
      "toggle_checkbox", "toggle_checkbox_range", "toggle_checkbox_visual", "select_checkbox",
    } do
      ok(type(U[name]) == "function", "missing utils." .. name)
    end
  end)

  it("rm_trailing_spaces", function()
    eq("a\nb", U.rm_trailing_spaces "a  \t\nb")
    eq("abc", U.rm_trailing_spaces "abc   ")
  end)

  it("_remove_empty_lines drops empty and whitespace-only lines (regression)", function()
    eq({ "a", "  b" }, U._remove_empty_lines { "a", "", "   ", "\t", "  b" })
  end)

  describe("checkboxes", function()
    for _, b in ipairs { "-", "*", "+", "1.", "2)" } do
      it("cycles item -> [ ] -> [x] -> no list for '" .. b .. "'", function()
        T.scratch { "  " .. b .. " item" }
        local text = #("  " .. b .. " ") -- column of "item"
        vim.api.nvim_win_set_cursor(0, { 1, text + 2 })
        U.toggle_checkbox()
        eq("  " .. b .. " [ ] item", vim.fn.getline ".")
        eq(text + 6, vim.api.nvim_win_get_cursor(0)[2], "cursor stays on the same text")
        U.toggle_checkbox()
        eq("  " .. b .. " [x] item", vim.fn.getline ".")
        U.toggle_checkbox()
        eq("  item", vim.fn.getline ".")
        eq(4, vim.api.nvim_win_get_cursor(0)[2], "cursor stays on the same text")
      end)
    end

    it("bare bullet gets an empty checkbox", function()
      T.scratch { "-" }
      U.toggle_checkbox()
      eq("- [ ] ", vim.fn.getline ".")
    end)

    it("partial states ([.] [o] [O] [/] …) -> [x]; headings unchanged", function()
      T.scratch { "- [.] a", "- [O] b", "- [/] c", "# header", "## sub" }
      for l = 1, 5 do U.toggle_checkbox(l) end
      eq({ "- [x] a", "- [x] b", "- [x] c", "# header", "## sub" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
    end)

    it("full cycle: plain -> list -> [ ] -> [x] -> plain (indent and cursor kept)", function()
      T.scratch { "  some text" }
      vim.api.nvim_win_set_cursor(0, { 1, 7 }) -- on "text"
      local states = { "  - some text", "  - [ ] some text", "  - [x] some text", "  some text" }
      local cols = { 9, 13, 13, 7 }
      for i, want in ipairs(states) do
        U.toggle_checkbox()
        eq(want, vim.fn.getline ".")
        eq(cols[i], vim.api.nvim_win_get_cursor(0)[2], "cursor on 'text' after step " .. i)
      end
      U.toggle_checkbox(nil, 2) -- count: two steps
      eq("  - [ ] some text", vim.fn.getline ".")
    end)

    it("empty line gets a bullet; blank lines in ranges are skipped", function()
      T.scratch { "" }
      U.toggle_checkbox()
      eq("- ", vim.fn.getline ".")
      T.scratch { "a", "", "b" }
      U.toggle_checkbox_range(1, 3)
      eq({ "- a", "", "- b" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
    end)

    it("toggle_checkbox_range / toggle_checkbox_visual", function()
      T.scratch { "- a", "- b", "- c" }
      U.toggle_checkbox_range(2, 1)
      eq({ "- [ ] a", "- [ ] b", "- c" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
      vim.api.nvim_win_set_cursor(0, { 2, 0 })
      vim.cmd "normal! Vj"
      U.toggle_checkbox_visual()
      eq({ "- [ ] a", "- [x] b", "- [ ] c" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
      eq("n", vim.fn.mode())
    end)

    it("select_checkbox replaces the marker", function()
      T.scratch({ "- [ ] task" }, "markdown")
      stub(vim.ui, "select", function(items, _, cb) cb(vim.iter(items):find(function(i) return i.char == "x" end)) end)
      U.select_checkbox()
      eq("- [x] task", vim.fn.getline ".")
    end)
  end)

  it("insert_list_bullet inserts at the first non-blank and shifts the cursor (regression)", function()
    T.scratch { "    text" }
    vim.api.nvim_win_set_cursor(0, { 1, 6 })
    U.insert_list_bullet()
    eq("    - text", vim.fn.getline ".")
    eq(8, vim.api.nvim_win_get_cursor(0)[2])
    U.insert_list_bullet "*"
    eq("    * - text", vim.fn.getline ".")
  end)

  describe("visual range", function()
    it("single line respects col_start/col_end", function()
      T.scratch { "foo bar baz" }
      vim.fn.setpos("'<", { 0, 1, 5, 0 })
      vim.fn.setpos("'>", { 0, 1, 7, 0 })
      eq("bar", U.get_visual_range())
    end)
    it("multi line applies col_end to the last line (regression)", function()
      T.scratch { "aa first", "middle", "last bb" }
      vim.fn.setpos("'<", { 0, 1, 4, 0 })
      vim.fn.setpos("'>", { 0, 3, 4, 0 })
      eq("first\nmiddle\nlast", U.get_visual_range())
    end)
    it("get_visual_lines returns whole lines", function()
      T.scratch { "a1", "b2", "c3" }
      vim.fn.setpos("'<", { 0, 1, 2, 0 })
      vim.fn.setpos("'>", { 0, 2, 1, 0 })
      eq("a1\nb2", U.get_visual_lines())
    end)
  end)

  describe("paths", function()
    local reg
    before_each(function()
      reg = {}
      stub(vim.fn, "setreg", function(r, v) reg[r] = v end)
      stub(vim, "notify", function() end)
      vim.cmd.edit(vim.fn.tempname() .. "/dir/file.txt")
    end)
    it("copy: unnamed register + clipboard, characterwise", function()
      local regs, orig = {}, vim.fn.setreg
      vim.fn.setreg = function(r, v, t) regs[r] = { v, t } return 0 end
      U.copy "echo 1"
      vim.fn.setreg = orig
      eq({ "echo 1", "v" }, regs['"'])
      eq({ "echo 1", "v" }, regs["+"])
    end)
    it("copy_absolute_path", function()
      U.copy_absolute_path()
      eq(vim.fn.expand "%:p", reg["+"])
    end)
    it("copy_relative_path", function()
      U.copy_relative_path()
      eq(vim.fn.fnamemodify(vim.fn.expand "%", ":~:."), reg["+"])
    end)
    it("copy_dir with and without quotes", function()
      U.copy_dir(false)
      eq(vim.fn.expand "%:p:h", reg["+"])
      U.copy_dir(true)
      eq('"' .. vim.fn.expand "%:p:h" .. '"', reg["+"])
    end)
    it("show_absolute_path notifies and does not copy", function()
      local shown
      stub(vim, "notify", function(m) shown = m end)
      U.show_absolute_path()
      eq(vim.fn.expand "%:p", shown)
      eq(nil, reg["+"])
    end)
  end)

  it("pandoc2 builds the pandoc command", function()
    local cmd
    stub(vim, "cmd", function(c) cmd = c end)
    U.pandoc2 "docx"
    ok(cmd:match '^!pandoc %% %-o "%%:p:r_%d%d%d%d%-%d%d%-%d%d%-T%d+%.docx"$', cmd)
  end)

  describe("opening", function()
    local opened
    before_each(function()
      opened = nil
      stub(vim.ui, "open", function(t) opened = t return {} end)
    end)
    it("execute / google use vim.ui.open", function()
      U.execute "https://x.org"
      eq("https://x.org", opened)
      T.scratch { "neovim" }
      U.google()
      eq("http://www.google.com/search?q=neovim", opened)
    end)
    it("sys_app_open opens a URL under the cursor", function()
      T.scratch { "see https://neovim.io/doc ok" }
      vim.api.nvim_win_set_cursor(0, { 1, 8 })
      U.sys_app_open "n"
      eq("https://neovim.io/doc", opened)
    end)
    it("sys_app_open falls back to the file directory for non-existing paths", function()
      vim.cmd.edit(vim.fn.tempname() .. "/x.md")
      vim.api.nvim_buf_set_lines(0, 0, -1, false, { "does/not/exist.txt" })
      U.sys_app_open "n"
      eq(vim.fn.expand "%:p:h", opened)
    end)
    it("openExplorer opens the current file dir", function()
      vim.cmd.edit(vim.fn.tempname() .. "/y.md")
      U.openExplorer()
      eq(vim.fn.expand "%:p:h", opened)
    end)
  end)

  it("cacheClean deletes nothing unless confirmed", function()
    package.loaded["kraxli.confirm_popup"] = { confirm = function() return 2 end }
    local deleted = false
    stub(vim.fn, "delete", function() deleted = true end)
    U.cacheClean()
    package.loaded["kraxli.confirm_popup"] = nil
    eq(false, deleted)
  end)

  it("quick_notification maps string levels", function()
    local level
    stub(vim, "notify", function(_, l) level = l end)
    U.quick_notification("x", "error")
    eq(vim.log.levels.ERROR, level)
    U.quick_notification "x"
    eq(vim.log.levels.INFO, level)
  end)

  it("vim_opt_toggle flips an option", function()
    stub(vim, "notify", function() end)
    vim.o.wrap = false
    U.vim_opt_toggle "wrap"
    eq(true, vim.o.wrap)
    U.vim_opt_toggle "wrap"
    eq(false, vim.o.wrap)
  end)

  it("toggle_qf opens and closes the quickfix window", function()
    vim.fn.setqflist({ { filename = "x", lnum = 1, text = "t" } })
    U.toggle_qf()
    local function qf_open()
      for _, w in ipairs(vim.fn.getwininfo()) do
        if w.quickfix == 1 then return true end
      end
      return false
    end
    eq(true, qf_open())
    U.toggle_qf()
    eq(false, qf_open())
  end)

  it("async_run fills the quickfix list", function()
    local done = false
    U.async_run({ "sh", "-c", "echo f.lua:1:2: E1 msg" }, function() done = true end)
    vim.wait(3000, function() return done end)
    ok(done, "async_run did not finish")
    local qf = vim.fn.getqflist()
    ok(vim.iter(qf):any(function(e) return e.lnum == 1 and e.text:match "msg" end), vim.inspect(qf))
  end)

  it("show_backlinks runs :Obsidian backlinks", function()
    local cmd
    stub(vim, "cmd", function(c) cmd = c end)
    U.show_backlinks()
    eq("Obsidian backlinks", cmd)
  end)

  it("create_undo is a no-op outside insert mode", function()
    local fed = false
    stub(vim.api, "nvim_feedkeys", function() fed = true end)
    U.create_undo()
    eq(false, fed)
  end)
end)
