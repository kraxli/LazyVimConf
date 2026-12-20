-- LSP (nvim-lspconfig via LazyVim) + mason: old diagnostics, servers and the <leader>l LSP group
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = { current_line = true, severity = { min = vim.diagnostic.severity.HINT } },
        underline = false,
      },
      servers = {
        ["*"] = {
          -- stylua: ignore
          keys = {
            { "<leader>l", "", desc = "+lsp" },
            { "<leader>la", vim.lsp.buf.code_action, desc = "Code action", mode = { "n", "x" }, has = "codeAction" },
            { "<leader>lr", vim.lsp.buf.rename, desc = "Rename", has = "rename" },
            { "<leader>lR", vim.lsp.buf.references, desc = "References", has = "references" },
            { "<leader>lu", vim.lsp.buf.references, desc = "Search usage / ref.", has = "references" },
            { "<leader>ls", function() Snacks.picker.lsp_symbols() end, desc = "Document symbols", has = "documentSymbol" },
            { "<leader>lG", function() Snacks.picker.lsp_workspace_symbols() end, desc = "Workspace symbols", has = "workspace/symbol" },
            { "<leader>ld", vim.diagnostic.open_float, desc = "Line diagnostics" },
            { "<leader>lD", function() Snacks.picker.diagnostics() end, desc = "Diagnostics" },
            { "<leader>li", function() Snacks.picker.lsp_config() end, desc = "LSP info" },
            { "<leader>lh", vim.lsp.buf.signature_help, desc = "Signature help", has = "signatureHelp" },
            { "<leader>lt", function() require("kraxli.inlay_hints").insert_line() end, desc = "Insert inlay hints (line)", has = "inlayHint" },
            { "<leader>lT", function() require("kraxli.inlay_hints").insert_buffer() end, desc = "Insert inlay hints (buffer)", has = "inlayHint" },
          },
        },
        markdown_oxide = { enabled = false }, -- would double marksman; also keeps mason-lspconfig from auto-enabling it
        typos_lsp = {},
        texlab = {
          -- stylua: ignore
          keys = {
            { "<leader>lB", "<cmd>LspTexlabBuild<cr>", desc = "LaTeX Build" },
            { "<leader>lF", "<cmd>LspTexlabForward<cr>", desc = "LaTeX Forward Search" },
          },
        },
      },
    },
  },
  {
    "mason-org/mason.nvim",
    -- stylua: ignore
    keys = { { "<leader>pm", "<cmd>Mason<cr>", desc = "Mason" } },
    opts = {
      ensure_installed = {
        -- only tools no LazyVim extra / configured LSP server installs already
        "selene", "shellcheck", "debugpy", "tree-sitter-cli",
      },
    },
  },
}
