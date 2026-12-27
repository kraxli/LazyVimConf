-- catppuccin (macchiato) with the old options; LazyVim colorscheme
return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      dim_inactive = { enabled = true, percentage = 0.25 },
      float = { solid = true, transparent = false },
      default_integrations = false,
      auto_integrations = true,
      integrations = {
        native_lsp = { inlay_hints = { background = false } },
      },
      custom_highlights = function(colors)
        return {
          LspInlayHint = { style = { "italic" } },
          ["@variable.parameter"] = { style = {} },
          ["@type.builtin"] = { style = {} },
          ["@module"] = { style = {} },
          ["@markup.link.url"] = { style = { "underline" } },
          ["@tag.attribute"] = { style = {} },
          ["@tag.attribute.tsx"] = { style = {} },
          CursorLineFold = { link = "CursorLineNr" },
          GitSignsCurrentLineBlame = { fg = colors.overlay0, style = { "italic" } },
        }
      end,
    },
  },
  { "LazyVim/LazyVim", opts = { colorscheme = "catppuccin-macchiato" } },
}
