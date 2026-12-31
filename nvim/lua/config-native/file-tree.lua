return {
  "nvim-neo-tree/neo-tree.nvim",
  version = "*",
  init = function()
    -- Load at startup only for `nvim <dir>`, so Neo-tree can take over the directory buffer.
    local is_directory_opened = vim.fn.argc() == 1 and vim.fn.isdirectory(tostring(vim.fn.argv(0))) == 1
    if is_directory_opened then require("neo-tree") end
  end,
  dependencies = {
    "MunifTanjim/nui.nvim",
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  cmd = "Neotree",
  keys = {
    { "<leader>e", ":Neotree toggle<CR>", desc = "NeoTree toggle", silent = true },
  },
  opts = {
    filesystem = {
      follow_current_file = { enabled = true, leave_dirs_open = true },
      use_libuv_file_watcher = true,
      hijack_netrw_behavior = "open_default",
    },
    window = {
      width = 30,
      position = "right",
      mappings = { l = "open", h = "close_node" },
    },
  },
}
