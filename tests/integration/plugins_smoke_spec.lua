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
  it("indent scope line: thin and drawn instantly", function()
    local o = require("lazyvim.util").opts "mini.indentscope"
    eq("▏", o.symbol)
    eq(0, o.draw.delay)
    eq(0, o.draw.animation(1, 10)) -- gen_animation.none(): no wait between steps
  end)
  it("removed plugins stay removed", function() eq(false, LazyVim.has "lua-json5") end)
end)
