T.boot()
describe("autocmds", function()
  it("kraxli augroups exist", function()
    for _, g in ipairs {
      "kraxli_text_spell", "kraxli_term_insert", "kraxli_q_close", "kraxli_special_close", "kraxli_vd_cache",
      "kraxli_text_files", "kraxli_prose_diagnostics", "kraxli_inlay_insert", "kraxli_autochdir",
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
  it("spelllang de,en for markdown", function()
    T.file("c.md", { "x" })
    eq("de,en", vim.bo.spelllang)
  end)
  it("sidekick terminal gets <Esc> passthrough", function()
    local buf = T.scratch {}
    vim.bo[buf].filetype = "sidekick_terminal"
    eq("<Esc>", vim.fn.maparg("<Esc>", "t", false, true).rhs)
    eq(1, vim.fn.maparg("<Esc>", "t", false, true).buffer)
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
end)
