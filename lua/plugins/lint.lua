-- nvim-lint (old nvim-lint.lua)
return {
  "mfussenegger/nvim-lint",
  opts = {
    events = { "BufWritePost", "BufReadPost", "InsertLeave", "TextChanged" },
    linters_by_ft = {
      lua = { "selene" },
      sh = { "shellcheck" },
      sql = { "sqlfluff" },
    },
    linters = {
      selene = {
        condition = function(ctx)
          return vim.fs.find("selene.toml", { path = ctx.filename, upward = true, type = "file" })[1] ~= nil
        end,
      },
    },
  },
}
