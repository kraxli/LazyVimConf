T.boot()
describe("plugin smoke", function()
  for _, p in ipairs {
    { "oil.nvim", "oil" }, { "iron.nvim", "iron.core" }, { "sidekick.nvim", "sidekick" }, { "quarto-nvim", "quarto" },
    { "obsidian.nvim", "obsidian" }, { "grug-far.nvim", "grug-far" }, { "quicker.nvim", "quicker" },
    { "smart-splits.nvim", "smart-splits" }, { "neogit", "neogit" }, { "overseer.nvim", "overseer" },
    { "uv.nvim", "uv" }, { "org.nvim", "org" },
  } do
    it(p[1] .. " loads", function()
      T.load(p[1])
      ok(pcall(require, p[2]), "require " .. p[2])
    end)
  end
  it("editing a directory opens oil", function()
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    vim.cmd.edit(dir)
    vim.wait(1000, function() return vim.bo.filetype == "oil" end)
    eq("oil", vim.bo.filetype)
  end)
  it("sidekick tools configured", function()
    local tools = LazyVim.opts("sidekick.nvim").cli.tools
    for _, t in ipairs { "claude", "gemini", "antigravity", "agy", "copilot" } do ok(tools[t], t) end
    eq(true, LazyVim.opts("sidekick.nvim").nes.enabled)
    ok(LazyVim.opts("nvim-lspconfig").servers.copilot, "copilot LSP for NES")
  end)
  it("<Tab> applies NES only with vim.g.kraxli_tab_nes (default false)", function()
    T.load "sidekick.nvim"
    LazyVim.opts "sidekick.nvim" -- resolves the opts functions (defines + gates the ai_nes action)
    eq(false, vim.g.kraxli_tab_nes)
    local Nes = require "sidekick.nes"
    local jumped = 0
    T.stub(Nes, "have", function() return true end)
    T.stub(Nes, "jump", function() jumped = jumped + 1 return true end)
    eq(nil, LazyVim.cmp.actions.ai_nes())
    eq(0, jumped)
    vim.g.kraxli_tab_nes = true
    local ret = LazyVim.cmp.actions.ai_nes()
    vim.g.kraxli_tab_nes = false
    eq(true, ret)
    eq(1, jumped)
  end)
  it("codecompanion: share file / line / selection, q hides, <leader>Cd closes (no request sent)", function()
    local function feed(k)
      vim.api.nvim_feedkeys(vim.keycode(k), "mx", false)
      vim.wait(100)
    end
    local buf = T.file("cc.lua", { "local a = 1", "local b = 2", "local c = 3" })
    local code_win = vim.api.nvim_get_current_win()
    local function to_line(n)
      vim.cmd.stopinsert()
      vim.api.nvim_set_current_win(code_win)
      vim.api.nvim_win_set_cursor(0, { n, 0 })
    end
    feed "<leader>Cf"
    local chat = require("codecompanion").last_chat()
    ok(chat, "chat created")
    ok(vim.iter(chat.context_items):any(function(i) return i.bufnr == buf end), "buffer shared")
    local function chat_text() return table.concat(vim.api.nvim_buf_get_lines(chat.bufnr, 0, -1, false), "\n") end
    to_line(3)
    feed "<leader>Ct"
    ok(chat_text():find("````lua\nlocal c = 3\n````", 1, true), chat_text())
    to_line(1)
    feed "Vj<leader>Cv"
    ok(chat_text():find("````lua\nlocal a = 1\nlocal b = 2\n````", 1, true), chat_text())
    vim.api.nvim_set_current_win(chat.ui.winnr) -- adding to a visible chat keeps the focus in the code window
    eq("Stop the current request", vim.fn.maparg("<C-c>", "n", false, true).desc)
    feed "q"
    eq(false, chat.ui:is_visible())
    eq(chat, require("codecompanion").last_chat())
    feed "<leader>Cd"
    eq(nil, require("codecompanion").last_chat())
  end)
  it("which-key popup navigation is installed", function()
    T.load "which-key.nvim"
    ok(require("which-key.state")._kraxli_nav, "kraxli.whichkey.setup() not applied")
  end)
  it("blink: nothing preselected, so <CR> doesn't accept an unpicked item", function()
    local o = require("lazyvim.util").opts "blink.cmp"
    eq(false, o.completion.list.selection.preselect)
    eq(true, o.completion.list.selection.auto_insert)
  end)
  it("which-key popup delay 300 ms (plugins 0), timeoutlen 300, localleader ,", function()
    local d = require("lazyvim.util").opts("which-key.nvim").delay
    eq(300, d { mode = "n", keys = "<Space>" })
    eq(0, d { mode = "n", keys = "'", plugin = "marks" })
    eq(300, vim.o.timeoutlen)
    eq(",", vim.g.maplocalleader)
  end)
  it("snacks picker: <C-c> copies the selected entry", function()
    local w = Snacks.picker.config.get({ source = "command_history" }).win -- final config (keys normalized)
    eq({ "kraxli_copy", mode = { "n", "i" } }, w.input.keys["<C-C>"])
    eq({ "kraxli_copy", mode = { "n", "x" } }, w.list.keys["<C-C>"])
    eq({ "kraxli_copy", mode = "n" }, w.input.keys.yy)
    eq({ "kraxli_copy", mode = "x" }, w.list.keys.y)
    eq({ "kraxli_visual_line", mode = "n" }, w.input.keys.V)
    local a = Snacks.picker.config.get({ source = "command_history" }).actions
    ok(type(a.kraxli_copy) == "function" and type(a.kraxli_visual) == "function", "copy / visual actions")
  end)
  it("no indent scope line in org / markdown", function()
    T.file("a.md", { "# x", "  - y" })
    eq(true, vim.b.miniindentscope_disable)
    T.file("a.org", { "* x", "  - y" })
    eq(true, vim.b.miniindentscope_disable)
    T.file("a.lua", { "if x then", "  y()", "end" })
    eq(nil, vim.b.miniindentscope_disable)
  end)
  it("org: new headings go after the previous entry's metadata, get SCHEDULED + CREATED lines, indented", function()
    local old = { "** TODO task", "   SCHEDULED: <2026-12-17 Thu>", "   CREATED: [2026-12-15 Tue 10:00]" }
    T.file("created.org", vim.list_extend(vim.deepcopy(old), { "* other" }))
    vim.wait(1000, function() return package.loaded["org"] ~= nil end)
    vim.api.nvim_win_set_cursor(0, { 1, 12 })
    require("org.structure").meta_return_heading({ pos = { 1, 12 } })
    local l = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    eq(old, vim.list_slice(l, 1, 3))
    eq("** ", l[4])
    ok(l[5]:match "^   SCHEDULED: <%d%d%d%d%-%d%d%-%d%d %a+>$", l[5])
    ok(l[6]:match "^   CREATED: %[%d%d%d%d%-%d%d%-%d%d %a+ %d%d:%d%d%]$", l[6])
    eq({ "* other" }, vim.list_slice(l, 7))
    eq(4, vim.api.nvim_win_get_cursor(0)[1])
    local o = require("lazyvim.util").opts "org.nvim"
    eq(true, o.adapt_indentation)
    eq("* TODO %?\n  SCHEDULED: %t\n  CREATED: %U", o.capture.templates.t.template)
  end)
  it("snippets/<lang>.json: `link` snippet for markdown and org", function()
    T.load "mini.snippets"
    local MS = require "mini.snippets"
    for ft, body in pairs { markdown = "[${1:text}](${2:$CLIPBOARD})$0", org = "[[${2:$CLIPBOARD}][${1:text}]]$0" } do
      local buf = T.file("snip." .. (ft == "markdown" and "md" or "org"), { "" })
      eq(ft, vim.bo[buf].filetype)
      local found
      for _, sn in ipairs(MS.default_prepare(MS.config.snippets, { context = { buf_id = buf, lang = ft } })) do
        if sn.prefix == "link" and sn.body == body then found = sn end
      end
      ok(found, ft .. ": link snippet loaded")
    end
  end)
  it("indent scope line: thin and drawn instantly", function()
    local o = require("lazyvim.util").opts "mini.indentscope"
    eq("▏", o.symbol)
    eq(0, o.draw.delay)
    eq(0, o.draw.animation(1, 10)) -- gen_animation.none(): no wait between steps
  end)
  it("AstroNvim icons: LazyVim icons, fold chars, neo-tree, trouble, blink menu", function()
    local i = require "kraxli.icons"
    eq(i.DiagnosticError .. " ", LazyVim.config.icons.diagnostics.Error)
    eq(i.GitChange .. " ", LazyVim.config.icons.git.modified)
    eq(i.DapBreakpoint .. " ", LazyVim.config.icons.dap.Breakpoint)
    eq(i.FoldClosed, vim.opt.fillchars:get().foldclose)
    eq(i.GitUntracked, require("lazyvim.util").opts("neo-tree.nvim").default_component_configs.git_status.symbols.untracked)
    eq(i.FoldOpened, require("lazyvim.util").opts("trouble.nvim").icons.indent.fold_open)
    T.load "blink.cmp"
    local k = require("lazyvim.util").opts("blink.cmp").completion.menu.draw.components.kind_icon
    local ctx = { item = { source_name = "LSP" }, kind = "Function", kind_icon = "x", icon_gap = " ", label = "f" }
    local icon, hl = require("mini.icons").get("lsp", "Function")
    eq(icon .. " ", k.text(ctx))
    eq(hl, k.highlight(ctx))
  end)
  it("git: uncommitted lines colour the line number (gitsigns numhl, no sign column)", function()
    if vim.fn.executable "git" == 0 then skip "git missing" end
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, "p")
    local git = { "git", "-C", dir, "-c", "user.name=t", "-c", "user.email=t@t", "-c", "core.hooksPath=/dev/null" }
    vim.fn.writefile({ "a", "b", "c" }, dir .. "/f.txt")
    vim.system(vim.list_extend(vim.deepcopy(git), { "init", "-q" })):wait()
    vim.system(vim.list_extend(vim.deepcopy(git), { "add", "f.txt" })):wait()
    vim.system(vim.list_extend(vim.deepcopy(git), { "commit", "-qm", "i" })):wait()
    vim.fn.writefile({ "a", "B", "c", "new" }, dir .. "/f.txt")
    vim.cmd.edit(dir .. "/f.txt")
    T.load "gitsigns.nvim"
    local function numhl()
      local r = {}
      for _, m in ipairs(vim.api.nvim_buf_get_extmarks(0, -1, 0, -1, { details = true })) do
        if m[4].number_hl_group then r[m[2]] = m[4].number_hl_group end
        ok(not (m[4].sign_text and m[4].sign_hl_group or ""):match "^GitSigns", "no git sign in the sign column")
      end
      return r
    end
    vim.wait(5000, function() return numhl()[3] ~= nil end)
    eq({ [1] = "GitSignsChangeNr", [3] = "GitSignsAddNr" }, numhl())
    vim.cmd "bwipeout!"
  end)
  it("command line: classic bottom line by default (vim.g.kraxli_cmdline), popup selectable", function()
    eq("classic", vim.g.kraxli_cmdline)
    local o = require("lazyvim.util").opts "noice.nvim"
    eq("cmdline", o.cmdline.view)
    eq("", o.cmdline.format.cmdline.icon)
    eq(false, o.cmdline.format.search_down.conceal)
    -- "popup" leaves LazyVim's noice cmdline untouched
    vim.g.kraxli_cmdline = "popup"
    local spec = dofile(vim.fn.stdpath "config" .. "/lua/plugins/noice.lua")
    local p = { cmdline = {} }
    spec.opts(nil, p)
    eq(nil, p.cmdline.view)
    eq(nil, p.cmdline.format)
    vim.g.kraxli_cmdline = "classic"
  end)
  it("git: changed lines' number = strong yellow (dark) / dark green (light), normal weight", function()
    local function fg(g) return vim.api.nvim_get_hl(0, { name = g, link = false }).fg end
    local bg = vim.o.background
    for mode, colour in pairs { dark = 0xffd700, light = 0x1b5e20 } do
      vim.o.background = mode
      for _, g in ipairs { "GitSignsChangeNr", "GitSignsStagedChangeNr", "GitSignsChangedeleteNr" } do
        eq(colour, fg(g), mode .. " " .. g)
      end
      eq(vim.api.nvim_get_hl(0, { name = "LineNr", link = false }).bold, vim.api.nvim_get_hl(0, { name = "GitSignsChangeNr" }).bold)
    end
    vim.o.background = bg
    vim.cmd.colorscheme "catppuccin-macchiato"
    eq(0xffd700, fg "GitSignsChangeNr") -- survives a colorscheme reload
  end)
  it("removed plugins stay removed", function() eq(false, LazyVim.has "lua-json5") end)
  it("own snippets: markdown code blocks + quarto/r/vue files, all bodies parse", function()
    T.load "mini.snippets"
    local MS = require "mini.snippets"
    T.file("s.md", { "# t", "" })
    local prefixes = {}
    for _, sn in ipairs(MS.default_prepare(MS.config.snippets)) do
      ok(pcall(MS.parse, sn.body), "parse " .. sn.prefix)
      prefixes[sn.prefix] = true
    end
    for _, p in ipairs { "codeblock-python", "codeblock-R", "qpython", "link", "linkk" } do ok(prefixes[p], p) end
    for _, f in ipairs { "markdown", "quarto", "r", "vue", "org" } do
      local path = vim.fn.stdpath "config" .. "/snippets/" .. f .. ".json"
      ok(pcall(vim.json.decode, table.concat(vim.fn.readfile(path), "\n")), path)
    end
  end)
  it("markdown: fast matchup query, % on ** and `, no rainbow-delimiters", function()
    T.load "vim-matchup"
    T.load "rainbow-delimiters.nvim"
    local files = vim.treesitter.query.get_files("markdown_inline", "matchup")
    eq({ vim.fn.stdpath "config" .. "/queries/markdown_inline/matchup.scm" }, files)
    local t = vim.uv.hrtime()
    ok(vim.treesitter.query.get("markdown_inline", "matchup"), "query")
    local ms = (vim.uv.hrtime() - t) / 1e6
    ok(ms < 100, ("matchup query compiled in %.0f ms"):format(ms))
    T.file("m.md", { "a **bold** and `code` b" })
    for from, to in pairs { [2] = 9, [15] = 20 } do -- 0-based columns (** jumps to the last *)
      vim.api.nvim_win_set_cursor(0, { 1, from })
      vim.cmd "normal %"
      eq(to, vim.api.nvim_win_get_cursor(0)[2])
    end
    eq(false, require("rainbow-delimiters").is_enabled(0))
  end)
end)
