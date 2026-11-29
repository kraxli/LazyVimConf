T.boot()
describe("user commands", function()
  local function exists(name) return vim.api.nvim_get_commands({})[name] ~= nil end
  it("global commands", function()
    for _, c in ipairs {
      "Q", "Qa", "HeaderPromote", "HeaderDemote", "Number", "WordCount", "CopyPathAbs", "CopyPathRel",
      "ShowPathAbs", "Pwd", "CopyDir", "CopyDirQuotes", "Cd2Nvim", "Plugins", "Ids", "HelpVim", "Bash",
      "TBash", "Cd2D", "Cd2Python", "InstallLinux", "InstallNvim", "Cd2Pkd",
    } do
      ok(exists(c), c)
    end
  end)
  it("plugin commands", function()
    for _, c in ipairs { "E", "O", "Explorer", "Nt", "Nexplorer", "Format", "OrgActions", "Tk", "ProseMode", "ProseModeOff", "ProseModeToggle" } do
      ok(exists(c), c)
    end
    T.load("iron.nvim", "uv.nvim", "overseer.nvim")
    for _, c in ipairs { "IronPythonSelect", "UVInit", "UVAddDefaults", "UVDeleteProject", "OverseerWatchRun", "AutoCompile", "Compile", "ViewOut", "ViewOutAuto", "Present" } do
      ok(exists(c), c)
    end
  end)
  it("buffer-local commands", function()
    local buf = T.file("a.md", { "# x" })
    local cmds = vim.api.nvim_buf_get_commands(buf, {})
    for _, c in ipairs { "Pandoc2Docx", "Pandoc2Html", "Pandoc2Pdf", "Pv", "Pc", "PreviewStart", "PreviewClose" } do
      ok(cmds[c], c)
    end
  end)
  it("not ported", function()
    eq(false, exists "KeyMaps")
    eq(false, exists "PreviewPick")
  end)
  it(":Cd2Nvim goes to the config dir (regression)", function()
    vim.cmd "Cd2Nvim"
    eq(vim.fn.resolve(vim.fn.stdpath "config"), vim.fn.resolve(vim.fn.getcwd()))
  end)
  it(":Number and :HeaderPromote", function()
    T.scratch { "a", "b" }
    vim.cmd "silent %Number"
    eq({ "1. a", "2. b" }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
  end)
  it(":CopyPathAbs uses the + register", function()
    T.file("p.txt", { "x" })
    local got
    stub(vim.fn, "setreg", function(r, v) got = { r, v } end)
    stub(vim, "notify", function() end)
    vim.cmd "CopyPathAbs"
    eq({ "+", vim.fn.expand "%:p" }, got)
  end)
  it("cnoreabbrevs expand only at the start of the : command line", function()
    for lhs, rhs in pairs { W = "w", ww = "w!", qq = "q!", X = "x" } do
      ok(vim.fn.maparg(lhs, "c", true, true).expr == 1, lhs .. " is an <expr> abbreviation")
    end
    -- at the start: :W writes the file
    local p = vim.fn.tempname() .. ".txt"
    vim.cmd.edit(p)
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { "written" })
    vim.fn.feedkeys(":W\r", "tx")
    eq({ "written" }, vim.fn.readfile(p))
    -- elsewhere: not expanded
    vim.fn.feedkeys(":let g:kraxli_abbr_test = 'W.a X'\r", "tx")
    eq("W.a X", vim.g.kraxli_abbr_test)
  end)
end)
