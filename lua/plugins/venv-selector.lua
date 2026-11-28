-- venv-selector (LazyVim lang.python) with the old <leader>vv key and options
return {
  "linux-cultist/venv-selector.nvim",
  optional = true,
  -- stylua: ignore
  keys = { { "<leader>vv", "<Cmd>VenvSelect<CR>", desc = "Activate virtual environment" } },
  opts = function(_, opts)
    opts.options = opts.options or {}
    opts.options.notify_user_on_venv_activation = false
    -- old anaconda_base_path / anaconda_envs_path (MAMBA_HOME) no longer exist in venv-selector
  end,
}
