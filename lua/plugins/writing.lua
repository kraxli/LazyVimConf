-- writing plugins (old writingX.lua + render-markdown*.lua)
local utils = function() return require "kraxli.utils" end

-- filetypes with markdown-style lists (bullets.vim + checkbox toggle)
local list_fts = { "markdown", "quarto", "gitcommit", "plaintex", "text", "tex" }

return {
  {
    "tpope/vim-abolish",
    lazy = true,
    cmd = { "Abolish", "Subvert", "S" },
    -- the corrections only act while typing: load on the first insert in one of these filetypes
    -- (old: on opening them, ~50 ms)
    init = function()
      local fts = { markdown = true, text = true, vimwiki = true, R = true, r = true, tex = true }
      vim.api.nvim_create_autocmd("InsertEnter", {
        group = vim.api.nvim_create_augroup("kraxli_abolish_load", { clear = true }),
        desc = "Load vim-abolish on first insert in a text filetype",
        callback = function(ev)
          if fts[vim.bo[ev.buf].filetype] then
            require("lazy").load { plugins = { "vim-abolish" } }
            return true -- delete this autocmd
          end
        end,
      })
    end,
    config = function()
      vim.cmd [[
        Abolish {despa,sepe}rat{e,es,ed,ing,ely,ion,ions,or}  {despe,sepa}rat{}
        Abolish {seperate} {separate}
        Abolish {infal}{a,}{tion,ted} {infl}{a}{}
        Abolish {ulita,ulit,utili,utli}mate {ulti}mate
        Abolish {anly,anyla,anali}sis {analy}sis
        Abolish {alos} {also}
        Abolish {boostrap} {bootstrap}
        Abolish {exlcl,exlc,exl}ud{e,ed} {excl}ud{}
        Abolish tri{nag,ng}{el}{s} tri{ang}{le}{s}
        Abolish {highlevel} {high-level}
        Abolish {occurence} {occurrence}
        Abolish {heterogen}{ous,ious} {heterogen}{eous}
        Abolish {tain}ing{s} {train}ing{s}
        Abolish {profit}{abe,abel} {profit}{able}
        Abolish {ifrs, IfRS} {IFRS}
        Abolish {ibrn, IBRN}{s} {IBNR}{s}
        Abolish {experiance}{s} {experience}{s}
        Abolish {dpylr} {dplyr}
        Abolish {experiance} {experience}
      ]]
    end,
  },
  {
    "iamcco/markdown-preview.nvim",
    -- loads on :MarkdownPreview* / <leader>cp / <leader>V / :Pv … (LazyVim's cmd + keys). The old filetype
    -- trigger cost ~340 ms on the first markdown file (its config re-runs every FileType autocmd).
    init = function()
      vim.g.mkdp_auto_close = 0
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("kraxli_md_preview", { clear = true }),
        pattern = { "markdown", "tex", "text", "org", "quarto" },
        desc = "Markdown-preview commands and keys",
        callback = function(ev)
          local cmd = function(name, rhs) vim.api.nvim_buf_create_user_command(ev.buf, name, rhs, { desc = rhs }) end
          cmd("PreviewStart", "MarkdownPreview")
          cmd("Pv", "MarkdownPreviewToggle")
          cmd("PreviewClose", "MarkdownPreviewStop")
          cmd("Pc", "MarkdownPreviewStop")
          vim.keymap.set("n", "<leader>V", "<cmd>MarkdownPreviewToggle<CR>", { buffer = ev.buf, desc = "Preview" })
        end,
      })
    end,
  },
  -- markdown preview: only markdown-preview.nvim (user decision); render-markdown (lang.markdown),
  -- markmap and glow (old config) are not used
  { "MeanderingProgrammer/render-markdown.nvim", enabled = false },
  {
    "HakonHarnes/img-clip.nvim",
    ft = { "markdown", "quarto", "latex" },
    cmd = { "PasteImage", "ImgClipDebug", "ImgClipConfig" },
    -- stylua: ignore
    keys = {
      { "<leader>P", "<CMD>PasteImage<CR>", desc = "Paste image from system clipboard" },
      { "<leader>zx", "<CMD>PasteImage<CR>", desc = "Paste Image" }, -- AstroNvim / telekasten key
    },
    opts = {
      default = {
        prompt_for_file_name = false,
        drag_and_drop = { insert_mode = true },
      },
    },
  },
  {
    "dkarter/bullets.vim",
    ft = list_fts,
    init = function()
      vim.g.bullets_enabled_file_types = list_fts
      vim.g.bullets_delete_last_bullet_if_empty = 2 -- like Word: <CR> on an empty item outdents, at level 1 removes the bullet
      vim.g.bullets_auto_indent_after_colon = 1
      vim.g.bullets_max_alpha_characters = 2
      vim.g.bullets_renumber_on_change = 1
      vim.g.bullets_nested_checkboxes = 1
      vim.g.bullets_checkbox_markers = " .oOx"
      vim.g.bullets_checkbox_partials_toggle = 1
      vim.g.bullets_set_mappings = 0
      vim.g.bullets_outline_levels = { "ROM", "ABC", "num", "abc", "rom", "std-" }
      -- filetype-aware custom mappings (old raw global nmap block dropped; gD/gP moved in here)
      vim.g.bullets_custom_mappings = {
        { "imap", "<cr>", "<Plug>(bullets-newline)" },
        { "noremap", "O", "k<Plug>(bullets-newline)" },
        { "nmap", "o", "<Plug>(bullets-newline)" },
        { "vmap", "gN", "<Plug>(bullets-renumber)" },
        { "nmap", "gN", "<Plug>(bullets-renumber)" },
        { "imap", "<C-t>", "<Plug>(bullets-demote)" },
        { "nmap", ">>", "<Plug>(bullets-demote)" },
        { "nmap", "> ", "<Plug>(bullets-demote)" },
        { "vmap", ">", "<Plug>(bullets-demote)" },
        { "nmap", "gD", "<Plug>(bullets-demote)" },
        { "imap", "<C-d>", "<Plug>(bullets-promote)" },
        { "nmap", "<<", "<Plug>(bullets-promote)" },
        { "vmap", "<", "<Plug>(bullets-promote)" },
        { "vmap", "< ", "<Plug>(bullets-promote)" },
        { "nmap", "gP", "<Plug>(bullets-promote)" },
      }
    end,
    -- stylua: ignore
    keys = {
      -- one checkbox toggle (kraxli/utils.lua): - x -> - [ ] x -> - [x] x -> - x
      { "<leader>zt", function() utils().toggle_checkbox(nil, vim.v.count1) end, desc = "Toggle checkbox ([count] states)" },
      { "<leader>zt", function() utils().toggle_checkbox_visual(vim.v.count1) end, mode = "x", desc = "Toggle checkboxes ([count] states)" },
      -- mark done: [count] items from the cursor line / the selected items -> - [x]
      { "<leader>zT", function() utils().mark_done_count(vim.v.count1) end, desc = "Mark task(s) done" },
      { "<leader>zT", function() utils().mark_done_visual() end, mode = "x", desc = "Mark tasks done" },
      -- <C-Space> only in list buffers (elsewhere it stays flash's treesitter selection)
      { "<C-Space>", function() utils().toggle_checkbox() end, ft = list_fts, desc = "Toggle checkbox" },
      { "<C-Space>", function() utils().toggle_checkbox_visual() end, mode = "x", ft = list_fts, desc = "Toggle checkboxes" },
    },
  },
  {
    "dhruvasagar/vim-table-mode",
    enabled = true,
    init = function()
      -- default prefix <leader>t clashes with the terminal keys (<leader>tf / <leader>td …)
      vim.g.table_mode_map_prefix = "<localleader>t"
    end,
  },
}
