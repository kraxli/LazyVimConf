-- neo-tree (LazyVim extra) with the old AstroNvim customisations; oil handles directories
local icons = require "kraxli.icons"

return {
  "nvim-neo-tree/neo-tree.nvim",
  -- stylua: ignore
  keys = {
    {
      "<leader>E",
      function()
        if vim.bo.filetype == "neo-tree" then
          vim.cmd.wincmd "p"
        else
          vim.cmd.Neotree "focus"
        end
      end,
      desc = "Toggle Explorer Focus",
    },
  },
  init = function()
    vim.api.nvim_create_user_command("Nt", "Neotree position=current", { desc = "Neotree in current window" })
    vim.api.nvim_create_user_command("Nexplorer", "Neotree position=current", { desc = "Neotree in current window" })
  end,
  opts = {
    commands = {
      grug_far_replace = function(state)
        local node = state.tree:get_node()
        require("kraxli.grug").open {
          prefills = { paths = node.type == "directory" and node:get_id() or vim.fn.fnamemodify(node:get_id(), ":h") },
        }
      end,
    },
    -- AstroNvim's icons (folders, expanders, modified, git status)
    default_component_configs = {
      indent = { expander_collapsed = icons.FoldClosed, expander_expanded = icons.FoldOpened },
      icon = {
        folder_closed = icons.FolderClosed,
        folder_open = icons.FolderOpen,
        folder_empty = icons.FolderEmpty,
        folder_empty_open = icons.FolderEmpty,
        default = icons.DefaultFile,
      },
      modified = { symbol = icons.FileModified },
      git_status = {
        symbols = {
          added = icons.GitAdd,
          deleted = icons.GitDelete,
          modified = icons.GitChange,
          renamed = icons.GitRenamed,
          untracked = icons.GitUntracked,
          ignored = icons.GitIgnored,
          unstaged = icons.GitUnstaged,
          staged = icons.GitStaged,
          conflict = icons.GitConflict,
        },
      },
    },
    filesystem = {
      hijack_netrw_behavior = "disabled", -- oil opens directories
      filtered_items = { always_show = { ".github", ".gitignore" } },
    },
    window = {
      mappings = {
        ["\\"] = "open_split",
        ["|"] = "open_vsplit",
        s = "noop",
        S = "grug_far_replace",
      },
    },
    nesting_rules = {
      docker = {
        pattern = "^dockerfile$",
        ignore_case = true,
        files = { ".dockerignore", "docker-compose.*", "dockerfile*" },
      },
      git_files = {
        pattern = "^%.gitignore$",
        files = { ".gitattributes", ".gitmodules", ".gitmessage", ".mailmap", ".git-blame*" },
      },
      readme = {
        pattern = "^readme.*",
        ignore_case = true,
        files = {
          "authors", "backers*", "changelog*", "citation*", "code_of_conduct*", "codeowners",
          "contributing*", "contributors", "copying*", "credits", "governance.md", "history.md",
          "license*", "maintainers", "readme*", "security.md", "sponsors*",
        },
      },
      tex = {
        pattern = "^(.*)%.tex$",
        files = {
          "_minted-%1", "%1.acn", "%1.acr", "%1.alg", "%1.aux", "%1.bbl", "%1.blg", "%1.fdb_latexmk",
          "%1.fls", "%1.glg", "%1.glo", "%1.gls", "%1.idx", "%1.ind", "%1.ist", "%1.lof", "%1.log",
          "%1.lot", "%1.out", "%1.pag", "%1.pdf", "%1.synctex.gz", "%1.toc", "%1.xdv",
        },
      },
      tool_versions = { pattern = "^%.tool-versions$", files = { ".rtx.toml" } },
    },
  },
}
