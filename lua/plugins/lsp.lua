-- LSP (nvim-lspconfig via LazyVim) + mason: old diagnostics, servers and the <leader>l LSP group
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = { current_line = true, severity = { min = vim.diagnostic.severity.HINT } },
        virtual_lines = false,
        underline = false,
        severity_sort = true,
        update_in_insert = false,
      },
      codelens = { enabled = false },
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
            { "K", function() return vim.lsp.buf.hover() end, desc = "Hover symbol details" },
            { "gD", vim.lsp.buf.declaration, desc = "Declaration of current symbol", has = "declaration" },
          },
        },
        markdown_oxide = {},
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
        "markdown-oxide", "typos-lsp", "marksman", "r-languageserver", "texlab", "taplo",
        "selene", "shellcheck", "sqlfluff", "black", "isort", "prettier", "shfmt", "stylua",
        "debugpy", "tree-sitter-cli", "markdownlint-cli2", "markdown-toc",
      },
    },
  },
}
