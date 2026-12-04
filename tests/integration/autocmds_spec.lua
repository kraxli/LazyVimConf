T.boot()
describe("autocmds", function()
  it("kraxli augroups exist", function()
    for _, g in ipairs {
      "kraxli_text_spell", "kraxli_term_insert", "kraxli_q_close", "kraxli_special_close", "kraxli_vd_cache",
      "kraxli_text_files", "kraxli_prose_diagnostics", "kraxli_autochdir",
      "kraxli_iron", "kraxli_quarto", "kraxli_sidekick_esc", "kraxli_lazygit_esc", "kraxli_mini_snippets_stop",
      "kraxli_org_lists", "kraxli_prose_caps", "kraxli_oil",
    } do
      ok(#vim.api.nvim_get_autocmds { group = g } > 0, g)
    end
  end)
  it("prose diagnostics are buffer-scoped (regression)", function()
    local lua_buf = T.file("a.lua", { "local x = 1" })
    local md_buf = T.file("a.md", { "# t" })
    eq(false, vim.diagnostic.is_enabled { bufnr = md_buf })
    eq(true, vim.diagnostic.is_enabled { bufnr = lua_buf })
    -- (is_enabled() without bufnr means "enabled in all buffers", so it is false here by design)
  end)
  it("q closes normal file buffers (buffer-local)", function()
    T.file("b.txt", { "x" })
    local d = vim.fn.maparg("q", "n", false, true)
    eq(1, d.buffer)
    eq("Delete buffer", d.desc)
  end)
  it("spelllang de_ch,en for markdown", function()
    T.file("c.md", { "x" })
    eq("de_ch,en", vim.bo.spelllang)
  end)
  local function check_double_esc(what)
    local m = vim.fn.maparg("<Esc>", "t", false, true)
    eq(1, m.buffer, what .. ": buffer-local <Esc>")
    eq(1, m.expr, what)
    eq("<Esc>", m.callback(), what .. ": first <Esc> goes to the app")
    eq("<C-\\><C-n>", m.callback(), what .. ": second <Esc> (within 200 ms) = normal mode")
    vim.wait(250)
    eq("<Esc>", m.callback(), what .. ": after the timeout <Esc> goes to the app again")
    eq("<C-\\><C-n>", vim.fn.maparg("<M-Esc>", "t", false, true).rhs, what .. ": fast <Esc><Esc> as <M-Esc>")
  end
  it("sidekick terminal: <Esc> to the CLI, <Esc><Esc> normal mode", function()
    local buf = T.scratch {}
    vim.bo[buf].filetype = "sidekick_terminal"
    check_double_esc "sidekick"
  end)
  it("lazygit terminal: <Esc> to lazygit, <Esc><Esc> normal mode", function()
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    local script = dir .. "/lazygit"
    vim.fn.writefile({ "#!/bin/sh", "exec cat" }, script)
    vim.fn.setfperm(script, "rwx------")
    vim.cmd.terminal(script)
    check_double_esc "lazygit"
    vim.cmd "bwipeout!"
  end)
  it("autochdir ignores URL buffers and files outside a project", function()
    local before = vim.fn.getcwd()
    local buf = vim.api.nvim_create_buf(true, false)
    vim.api.nvim_buf_set_name(buf, "oil:///tmp/")
    vim.api.nvim_set_current_buf(buf)
    eq(before, vim.fn.getcwd())
    local dir = vim.fn.tempname() -- no project markers
    vim.fn.mkdir(dir, "p")
    vim.fn.writefile({ "x" }, dir .. "/loose.txt")
    vim.cmd.edit(dir .. "/loose.txt")
    ok(vim.fn.resolve(vim.fn.getcwd()) ~= vim.fn.resolve(dir), "cd'd into a non-project dir")
  end)
  it("autochdir to the project root", function()
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir .. "/sub", "p")
    vim.fn.writefile({ "[project]" }, dir .. "/pyproject.toml")
    vim.fn.writefile({ "x = 1" }, dir .. "/sub/m.py")
    vim.cmd.edit(dir .. "/sub/m.py")
    vim.wait(200)
    eq(vim.fn.resolve(dir), vim.fn.resolve(vim.fn.getcwd()))
  end)
  it("<C-c> copies / <C-v> pastes in the command-line window", function()
    local stub_setreg = {}
    local orig = vim.fn.setreg
    vim.fn.setreg = function(r, v, t) stub_setreg[r] = v return 0 end -- never touch the real clipboard
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(buf)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "echo 'one'", "edit foo.txt" })
    vim.api.nvim_exec_autocmds("CmdwinEnter", { buffer = buf })
    vim.api.nvim_win_set_cursor(0, { 2, 0 })
    vim.fn.maparg("<C-c>", "n", false, true).callback()
    vim.fn.setreg = orig
    eq("edit foo.txt", stub_setreg['"'])
    eq("y", vim.fn.maparg("<C-c>", "x", false, true).rhs)
    eq("p", vim.fn.maparg("<C-v>", "n", false, true).rhs)
    eq("P", vim.fn.maparg("<C-v>", "x", false, true).rhs)
    ok(vim.fn.maparg("<C-v>", "i", false, true).buffer == 1, "insert <C-v> is buffer-local")
    vim.api.nvim_buf_delete(buf, { force = true })
  end)
end)
