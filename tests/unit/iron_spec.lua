local function fresh()
  package.loaded["kraxli.iron"] = nil
  return require "kraxli.iron"
end

describe("iron helpers", function()
  describe("python backend", function()
    local exe, path, lock
    before_each(function()
      exe, path, lock = {}, {}, nil
      stub(vim.fn, "executable", function(n) return exe[n] and 1 or 0 end)
      stub(vim.fn, "exepath", function(n) return path[n] or "" end)
      stub(vim.fs, "find", function() return { lock } end)
    end)
    it("uv project -> uv run ipython", function()
      exe.uv, lock = true, "/proj/uv.lock"
      eq({ "uv", "run", "--project", "/proj", "--with", "ipython", "ipython", "--pylab=qt", "--no-autoindent" }, fresh()._py_command())
    end)
    it("no uv.lock -> ipython", function()
      exe.uv, path.ipython = true, "/usr/bin/ipython"
      eq({ "/usr/bin/ipython", "--pylab=qt", "--no-autoindent" }, fresh()._py_command())
    end)
    it("no ipython -> python3 -i", function()
      path.python3 = "/usr/bin/python3"
      eq({ "/usr/bin/python3", "-i" }, fresh()._py_command())
    end)
    it("unavailable backend errors", function()
      local I = fresh()
      I.py_backend = "ipython"
      ok(not pcall(I.py_repl_command))
    end)
  end)

  describe("REPL snippets", function()
    local sent
    before_each(function()
      sent = {}
      package.loaded.iron = { core = { send = function(ft, code) table.insert(sent, { ft, code }) end } }
    end)
    local cases = {
      { "df_head", "df.head()", "head(df)" },
      { "df_tail", "df.tail()", "tail(df)" },
      { "df_columns", "df.columns", "names(df)" },
      { "object_summary", "df.describe()", "summary(df)" },
      { "dim_shape", "df.shape", "dim(df)" },
      { "get_var_type", "type(df)", "typeof(df)" },
      { "view_var", "df.head()", "View(df)" },
    }
    for _, c in ipairs(cases) do
      it(c[1] .. " python / r", function()
        local I = fresh()
        T.scratch({ "df" }, "python")
        I[c[1]]()
        T.scratch({ "df" }, "r")
        I[c[1]]()
        package.loaded.iron = nil
        eq({ { "python", { c[2] } }, { "r", { c[3] } } }, sent)
      end)
    end
    it("reset_clear / quit / debug_quit / file_run", function()
      local I = fresh()
      T.scratch({}, "python")
      I.reset_clear()
      I.quit()
      I.debug_quit()
      eq({ { "python", { "%reset -f" } }, { "python", { "quit()" } }, { "python", { "quit" } } }, sent)
      package.loaded.iron = nil
    end)
    it("get_vriable_name in normal mode is <cword>", function()
      T.scratch { "my_var = 1" }
      eq("my_var", fresh().get_vriable_name())
    end)
  end)
end)
