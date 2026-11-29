describe("filetypes", function()
  local m = function(name) return vim.filetype.match { filename = name } end
  it("extensions / filenames / patterns", function()
    eq("quarto", m "x.qmd")
    eq("quarto", m "x.Rmd")
    eq("quarto", m "x.rmd")
    eq("yaml.docker-compose", m "docker-compose.yml")
    -- Micah's rules dropped: Neovim's own detection applies
    eq("env", m ".env.local")
    eq("kitty", m "/home/u/.config/kitty/kitty.conf")
    eq("yaml", m "/p/roles/a/tasks/main.yml")
  end)
end)
