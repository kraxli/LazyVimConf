T.boot()
describe("extras", function()
  local extras = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath "config" .. "/lazyvim.json"), "\n")).extras
  local has = function(e) return vim.tbl_contains(extras, "lazyvim.plugins.extras." .. e) end
  it("added extras", function()
    for _, e in ipairs { "editor.snacks_picker", "ai.copilot", "test.core" } do ok(has(e), e) end
  end)
  it("removed extras", function()
    for _, e in ipairs { "editor.fzf", "editor.telescope", "coding.luasnip", "editor.mini-files", "editor.mini-diff", "editor.illuminate", "lsp.none-ls", "ui.alpha", "util.gitui" } do
      ok(not has(e), e)
    end
  end)
  it("plugins", function()
    eq(false, LazyVim.has "fzf-lua")
    eq(false, LazyVim.has "noice.nvim")
    eq(false, LazyVim.has "mini.files")
    for _, p in ipairs { "oil.nvim", "iron.nvim", "sidekick.nvim", "copilot.lua", "smart-splits.nvim", "telekasten.nvim", "quarto-nvim", "R.nvim", "neogit", "codediff.nvim", "uv.nvim", "vim-table-mode" } do
      ok(LazyVim.has(p), p)
    end
    eq("snacks", vim.g.lazyvim_picker)
  end)
end)
