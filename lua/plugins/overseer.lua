-- overseer.nvim (LazyVim extra): old templates/commands on <leader>m; <leader>o = orgmode
local kos = require "kraxli.os"
local prefix = "<leader>m"

local function exe(name) return kos.is_unix and name or name .. ".exe" end

local templates = {
  {
    name = "compile with compiler",
    builder = function()
      local cmd = "compiler"
      local ft = vim.bo.filetype
      if ft == "cpp" then
        cmd = "g++"
      elseif ft == "python" then
        cmd = exe "python"
      elseif ft == "r" or ft == "R" then
        cmd = exe "Rscript" -- old unix check was always true; now via kraxli.os
      end
      return { cmd = { cmd }, args = { vim.fn.expand "%:p" } }
    end,
  },
  {
    name = "view file output",
    builder = function()
      local cmd, args = "opout", vim.fn.expand "%:p"
      local ft = vim.bo.filetype
      if ft == "cpp" then
        cmd, args = vim.fn.expand "%:p:r" .. ".out", ""
      elseif ft == "python" then
        cmd = exe "python" -- old unix check was always true; now via kraxli.os
      elseif ft == "r" or ft == "R" then
        cmd = exe "Rscript"
      end
      return { cmd = { cmd }, args = { args } }
    end,
  },
  {
    name = "present with pdfpc",
    builder = function() return { cmd = { "pdfpc" }, args = { vim.fn.expand "%:r" .. ".pdf" } } end,
    condition = { callback = function() return vim.fn.filereadable(vim.fn.expand "%:r" .. ".pdf") == 1 end },
  },
  {
    name = "g++ build",
    builder = function()
      local file, file_out = vim.fn.expand "%:p", vim.fn.expand "%:p:r"
      return {
        cmd = { "g++" },
        args = { file, "-std=c++17", "-Wall", "-Wextra", "-o", file_out .. ".out" },
        components = { { "on_output_quickfix", open = true }, "default" },
      }
    end,
    condition = { filetype = { "cpp" } },
  },
  {
    name = "run script",
    builder = function()
      local file = vim.fn.expand "%:p"
      local ft = vim.bo.filetype
      local cmd = (ft == "r" or ft == "R") and "Rscript" or ft
      cmd = { exe(cmd) }
      if ft == "go" then cmd = { "go", "run" } end
      return {
        cmd = cmd,
        args = { file },
        components = {
          { "on_output_quickfix", set_diagnostics = true, open = false },
          "on_result_diagnostics",
          "default",
        },
      }
    end,
    condition = { filetype = { "sh", "python", "go", "R", "r" } },
  },
}

local function view_out()
  require("overseer").run_task({ name = "view file output" }, function(task)
    if task then
      local ft = vim.bo.filetype
      if ft == "cpp" or ft == "python" or ft == "R" then require("overseer").run_action(task, "open vsplit") end
    else
      vim.notify("No viewer implemented", vim.log.levels.ERROR)
    end
  end)
end

return {
  "stevearc/overseer.nvim",
  optional = true,
  specs = {
    {
      -- the overseer extra labels <leader>o "overseer"; overseer is on <leader>m here, <leader>o is org
      "folke/which-key.nvim",
      optional = true,
      opts = function(_, opts)
        opts.spec = vim.tbl_filter(
          function(s) return not (type(s) == "table" and s[1] == "<leader>o" and s.group == "overseer") end,
          opts.spec or {}
        )
      end,
    },
  },
  -- stylua: ignore
  keys = function()
    return {
      { prefix, "", desc = "+ Overseer" },
      { prefix .. "a", "<Cmd>OverseerTaskAction<CR>", desc = "Task action" }, -- old OverseerQuickAction (gone in overseer v2)
      { prefix .. "i", "<Cmd>checkhealth overseer<CR>", desc = "Overseer Info" }, -- old OverseerInfo (gone in overseer v2)
      { prefix .. "k", "<Cmd>Compile<CR>", desc = "Compile" },
      { prefix .. "K", "<Cmd>AutoCompile<CR>", desc = "Auto Compile" },
      { prefix .. "<CR>", "<Cmd>OverseerToggle<CR>", desc = "Overseer" },
      { prefix .. "p", "<Cmd>Present<CR>", desc = "Present file output" },
      { prefix .. "r", "<Cmd>OverseerRun<CR>", desc = "Run" },
      { prefix .. "v", "<Cmd>ViewOut<CR>", desc = "View Output" },
      { prefix .. "V", "<Cmd>ViewOutAuto<CR>", desc = "Auto View Output" },
      { prefix .. "w", "<Cmd>OverseerWatchRun<CR>", desc = "Watch Run" },
    }
  end,
  opts = {
    task_list = {
      keymaps = {
        ["<C-l>"] = false,
        ["<C-h>"] = false,
        ["<C-k>"] = false,
        ["<C-j>"] = false,
        q = { "<Cmd>close<CR>", desc = "Close task list" },
        ["<C-p>"] = "keymap.scroll_output_up",
        ["<C-n>"] = "keymap.scroll_output_down",
      },
    },
  },
  config = function(_, opts)
    local overseer = require "overseer"
    overseer.setup(opts)
    for _, t in ipairs(templates) do
      overseer.register_template(t)
    end
    local cmd = vim.api.nvim_create_user_command
    cmd("OverseerWatchRun", function()
      overseer.run_task({ name = "run script" }, function(task)
        if task then
          local main_win = vim.api.nvim_get_current_win()
          overseer.run_action(task, "open vsplit")
          vim.api.nvim_set_current_win(main_win)
        else
          vim.notify("WatchRun not supported for filetype " .. vim.bo.filetype, vim.log.levels.ERROR)
        end
      end)
    end, { desc = "Run the current script and watch the output" })
    cmd("AutoCompile", function()
      overseer.run_task({ name = "compile with compiler" }, function(task)
        if task then
          task:add_component { "restart_on_save", paths = { vim.fn.expand "%:p" } }
        else
          vim.notify("Error setting up auto compilation", vim.log.levels.ERROR)
        end
      end)
    end, { desc = "Automatically compile the current file with `compiler` on save" })
    cmd("Compile", function() overseer.run_task { name = "compile with compiler" } end, {
      desc = "Compile the current file with `compiler`",
    })
    cmd("ViewOut", view_out, { desc = "View the current file output with `opout`" })
    cmd("ViewOutAuto", view_out, { desc = "View the current file output with `opout`" })
    cmd("Present", function()
      overseer.run_task({ name = "present with pdfpc" }, function(task)
        if not task then vim.notify("Unable to start presentation", vim.log.levels.ERROR) end
      end)
    end, { desc = "Present the current file with `pdfpc`" })
  end,
}
