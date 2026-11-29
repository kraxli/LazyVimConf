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
    eq(false, LazyVim.opts("sidekick.nvim").nes.enabled)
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
  it("which-key popup delay 50 ms (plugins 0), timeoutlen 200", function()
    local d = require("lazyvim.util").opts("which-key.nvim").delay
    eq(50, d { mode = "n", keys = "<Space>" })
    eq(0, d { mode = "n", keys = "'", plugin = "marks" })
    eq(200, vim.o.timeoutlen)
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
  it("removed plugins stay removed", function() eq(false, LazyVim.has "lua-json5") end)
end)
