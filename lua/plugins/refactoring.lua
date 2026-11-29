-- refactoring.nvim (LazyVim extra): <leader>r is the REPL prefix, so every key moves to <leader>R
return {
  "ThePrimeagen/refactoring.nvim",
  optional = true,
  keys = function(_, keys)
    local ret = {}
    for _, k in ipairs(keys) do
      if type(k[1]) == "string" and k[1]:sub(1, #"<leader>r") == "<leader>r" then
        k = vim.deepcopy(k)
        k[1] = "<leader>R" .. k[1]:sub(#"<leader>r" + 1)
        if k[1] == "<leader>R" then k.desc = "+refactor / rest" end -- shared with util.rest (kulala, .http files)
      end
      table.insert(ret, k)
    end
    return ret
  end,
}
