-- outline.nvim (LazyVim extra editor.outline): <leader>cs / <leader>lS (AstroNvim key) toggle the outline.
--
-- quarto (user request): markdown headers when the cursor is in markdown, the code symbols of the cell's
-- language when it is in a code cell. In quarto buffers the only symbol provider is otter-ls, which answers
-- for the language at the cursor (nothing in markdown), so the outline showed whatever it got.
-- Decided once per key press (no autocmds, nothing at file open): `vim.b.kraxli_outline_md` makes the LSP
-- provider decline the buffer, so outline.nvim's markdown provider (quarto added to its filetypes; skips
-- code cells and YAML front matter) lists the headers.

--- language of the otter code cell at the cursor, or "markdown" (also when otter is not active)
local function quarto_lang(buf)
  local ok, keeper = pcall(require, "otter.keeper")
  return ok and keeper.get_current_language_context(buf) or "markdown"
end

local function toggle()
  local outline = require "outline"
  local buf = vim.api.nvim_get_current_buf()
  if vim.bo[buf].filetype ~= "quarto" then return outline.toggle() end
  local lang = quarto_lang(buf)
  local changed = vim.b[buf].kraxli_outline_lang ~= lang
  vim.b[buf].kraxli_outline_lang = lang
  vim.b[buf].kraxli_outline_md = lang == "markdown"
  if changed and outline.is_open() then return outline.refresh() end -- open: switch instead of closing
  outline.toggle()
end

return {
  "hedyhli/outline.nvim",
  keys = {
    { "<leader>cs", toggle, desc = "Toggle Outline" },
    { "<leader>lS", toggle, desc = "Symbols outline" },
  },
  opts = function(_, opts)
    opts.providers = opts.providers or {}
    opts.providers.markdown = { filetypes = { "markdown", "quarto" } }
    -- quarto: code symbols + variables / constants, and String = the markdown provider's headers
    local filter = opts.symbols.filter
    filter.quarto = vim.list_extend(vim.deepcopy(filter.default), { "Variable", "Constant", "String" })
  end,
  config = function(_, opts)
    require("outline").setup(opts)
    local lsp = require "outline.providers.nvim-lsp"
    local supports = lsp.supports_buffer
    lsp.supports_buffer = function(bufnr, ...)
      local b = (bufnr == nil or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
      if vim.bo[b].filetype == "quarto" then
        if vim.b[b].kraxli_outline_md then return false end
        -- outline.nvim takes the first client with symbols; on quarto buffers that can be r_language_server,
        -- which never answers there: ask otter-ls (-> the cell's language server)
        local otter = vim.lsp.get_clients({ bufnr = b, name = "otter-ls[" .. b .. "]" })[1]
        if otter then return true, { client = otter } end
      end
      return supports(bufnr, ...)
    end
  end,
}
