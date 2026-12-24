-- LSP (nvim-lspconfig via LazyVim) + mason: old diagnostics, servers, extra <leader>c LSP keys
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
            -- LazyVim's <leader>c… LSP keys plus (user request, replacing the old <leader>l group):
            -- AstroNvim keys: [r / ]r = LazyVim's [[ / ]] (references of the word under the cursor),
            -- insert <C-s> = signature help (LazyVim: <C-k>)
            { "]r", function() Snacks.words.jump(vim.v.count1) end, has = "documentHighlight", desc = "Next reference", enabled = function() return Snacks.words.is_enabled() end },
            { "[r", function() Snacks.words.jump(-vim.v.count1) end, has = "documentHighlight", desc = "Previous reference", enabled = function() return Snacks.words.is_enabled() end },
            { "<C-s>", vim.lsp.buf.signature_help, mode = "i", desc = "Signature help", has = "signatureHelp" },
            { "<leader>cu", function() Snacks.picker.lsp_references() end, desc = "Search usage / references", has = "references" },
            { "<leader>ch", function() require("kraxli.inlay_hints").insert_line() end, desc = "Insert inlay hints (line)", has = "inlayHint" },
            { "<leader>cH", function() require("kraxli.inlay_hints").insert_buffer() end, desc = "Insert inlay hints (buffer)", has = "inlayHint" },
          },
        },
        markdown_oxide = { enabled = false }, -- would double marksman; also keeps mason-lspconfig from auto-enabling it
        typos_lsp = {},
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
