-- oil.nvim: file browser/editor (ported from the old oil.lua)

-- <leader>O / <M-BS>: open oil, or close it when already in an oil buffer
local function toggle_oil()
  if vim.bo.filetype == "oil" then require("oil").close() else vim.cmd.Oil() end
end

return {
  "stevearc/oil.nvim",
  cmd = "Oil",
  -- stylua: ignore
  keys = {
    { "<leader>O", function() toggle_oil() end, desc = "Toggle Oil Filebrowser" },
    { "<M-BS>", function() toggle_oil() end, desc = "Toggle Oil Filebrowser" },
  },
  init = function()
    -- start oil on startup lazily if necessary
    if vim.fn.argc() == 1 then
      local arg = vim.fn.argv(0) --[[@as string]]
      local stat = vim.uv.fs_stat(arg)
      local adapter = string.match(arg, "^([%l-]*)://")
      if (stat and stat.type == "directory") or adapter == "oil-ssh" then require "oil" end
    end

    -- user commands
    for _, name in ipairs { "E", "O", "Explorer" } do
      vim.api.nvim_create_user_command(name, function() vim.cmd.Oil() end, { desc = "Oil file browser" })
    end

    local group = vim.api.nvim_create_augroup("oil_start", { clear = true })
    vim.api.nvim_create_autocmd("BufNew", {
      group = group,
      desc = "start oil when editing a directory",
      callback = function()
        if package.loaded["oil"] then
          pcall(vim.api.nvim_del_augroup_by_name, "oil_start")
        elseif vim.fn.isdirectory(vim.fn.expand "<afile>") == 1 then
          require "oil"
          pcall(vim.api.nvim_del_augroup_by_name, "oil_start")
        end
      end,
    })

    local settings = vim.api.nvim_create_augroup("kraxli_oil", { clear = true })
    vim.api.nvim_create_autocmd("FileType", {
      group = settings,
      pattern = "oil",
      desc = "Disable view saving for oil buffers",
      callback = function(args) vim.b[args.buf].view_activated = false end,
    })
    vim.api.nvim_create_autocmd("User", {
      group = settings,
      pattern = "OilActionsPost",
      desc = "Wipe buffers of files deleted in oil",
      callback = function(args)
        if args.data.err then return end
        for _, action in ipairs(args.data.actions) do
          if action.type == "delete" then
            local _, path = require("oil.util").parse_url(action.url)
            local bufnr = vim.fn.bufnr(path)
            if bufnr ~= -1 then Snacks.bufdelete { buf = bufnr, force = true, wipe = true } end
          end
        end
      end,
    })
  end,
  opts = function(_, opts)

    -- git status cache
    local git_avail = vim.fn.executable "git" == 1
    local function parse_output(commands)
      local ok, res = pcall(function() return vim.system(commands, { text = true }):wait() end)
      local result, ret = (ok and res.code == 0) and res.stdout or nil, {}
      if result then
        for line in vim.gsplit(result, "\n", { plain = true, trimempty = true }) do
          ret[line:gsub("/$", "")] = true
        end
      end
      return ret
    end
    local git_status_index = function(self, key)
      local ignore = { "git", "-C", key, "ls-files", "--ignored", "--exclude-standard", "--others", "--directory" }
      local tracked = { "git", "-C", key, "ls-tree", "HEAD", "--name-only" }
      local ret = { ignored = parse_output(ignore), tracked = parse_output(tracked) }
      rawset(self, key, ret)
      return ret
    end
    local new_git_status = function() return setmetatable({}, { __index = git_status_index }) end
    local git_status = new_git_status()
    -- clear git status cache on refresh
    local refresh = require("oil.actions").refresh
    local orig_refresh = refresh.callback
    refresh.callback = function(...)
      git_status = new_git_status()
      return orig_refresh(...)
    end

    local perm_hlgroups = { r = "DiagnosticSignWarn", w = "DiagnosticSignError", x = "DiagnosticSignOk" }
    local columns = {
      icon = { "icon" }, -- glyphs from mini.icons (oil ignores default_file/directory when mini.icons is set up)
      permissions = {
        "permissions",
        highlight = function(perm_str)
          local hls = {}
          for i = 1, #perm_str do
            local char = perm_str:sub(i, i)
            table.insert(hls, { perm_hlgroups[char] or "NonText", i - 1, i })
          end
          return hls
        end,
      },
      size = { "size", highlight = "String" },
      mtime = { "mtime", highlight = "Function" },
    }
    local simple, detailed = { columns.icon }, { columns.permissions, columns.size, columns.mtime, columns.icon }

    return vim.tbl_deep_extend("force", opts or {}, {
      columns = simple,
      skip_confirm_for_simple_edits = true,
      prompt_save_on_select_new_entry = false,
      watch_for_changes = true,
      win_options = { winbar = "%{v:lua.require('oil').get_current_dir()}" },
      keymaps = {
        gd = {
          desc = "Toggle detailed file view",
          callback = function() require("oil").set_columns(#require("oil.config").columns == 1 and detailed or simple) end,
        },
        R = "actions.refresh",
        ["<C-Tab>"] = "actions.close",
        S = {
          desc = "Search/Replace in directory",
          callback = function() require("kraxli.grug").open { prefills = { paths = require("oil").get_current_dir() } } end,
        },
      },
      lsp_file_methods = { autosave_changes = "unmodified" },
      view_options = {
        is_hidden_file = function(name, bufnr)
          local dir = require("oil").get_current_dir(bufnr)
          local is_hidden = vim.startswith(name, ".") and name ~= ".."
          -- if no git or no local directory (e.g. for ssh connections), just hide dotfiles
          if not git_avail or not dir then return is_hidden end
          -- dotfiles are considered hidden unless tracked
          if is_hidden then
            return not git_status[dir].tracked[name]
          else
            return git_status[dir].ignored[name] -- gitignored files are hidden
          end
        end,
        is_always_hidden = function(name) return name == ".." end,
      },
      preview_win = {
        win_options = { foldcolumn = "0", number = false, relativenumber = false, signcolumn = "no" },
      },
    })
  end,
}
