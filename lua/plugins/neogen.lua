-- neogen (LazyVim coding.neogen extra) with the old <leader>A keys and conventions
local prefix = "<leader>A"
local gen = function(type) return function() require("neogen").generate(type and { type = type } or nil) end end
return {
  "danymat/neogen",
  -- stylua: ignore
  keys = {
    { prefix, "", desc = "+󰏫 Annotate" },
    { prefix .. "<CR>", gen(), desc = "Current" },
    { prefix .. "c", gen "class", desc = "Class" },
    { prefix .. "f", gen "func", desc = "Function" },
    { prefix .. "t", gen "type", desc = "Type" },
    { prefix .. "F", gen "file", desc = "File" },
  },
  opts = {
    snippet_engine = "mini",
    languages = {
      lua = { template = { annotation_convention = "emmylua" } },
      typescript = { template = { annotation_convention = "tsdoc" } },
      typescriptreact = { template = { annotation_convention = "tsdoc" } },
    },
  },
}
