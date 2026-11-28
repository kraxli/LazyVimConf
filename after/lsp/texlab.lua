-- texlab settings (from the AstroNvim config). The <leader>lB / <leader>lF keys live in
-- lua/plugins/lsp.lua (servers.texlab.keys); an on_attach here would replace lspconfig's,
-- which creates the :LspTexlab* commands.
return {
  settings = {
    texlab = {
      build = { onSave = true },
      forwardSearch = { executable = "zathura", args = { "--synctex-forward", "%l:1:%f", "%p" } },
    },
  },
}
