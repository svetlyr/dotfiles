-- The first vim.ui.select call loads Telescope, whose ui-select extension then replaces the function.
local function load_on_first_select()
  local original_select = vim.ui.select
  ---@diagnostic disable-next-line: duplicate-set-field
  vim.ui.select = function(...)
    vim.ui.select = original_select
    require("lazy").load({ plugins = { "telescope.nvim" } })
    return vim.ui.select(...)
  end
end

local function search_current_buffer()
  local dropdown = require("telescope.themes").get_dropdown({ winblend = 10, previewer = false })
  require("telescope.builtin").current_buffer_fuzzy_find(dropdown)
end

return {
  "nvim-telescope/telescope.nvim",
  cmd = "Telescope",
  branch = "master",
  init = load_on_first_select,
  keys = {
    { "<leader>sh", "<cmd>Telescope help_tags<CR>", desc = "[S]earch [H]elp" },
    { "<leader>sk", "<cmd>Telescope keymaps<CR>", desc = "[S]earch [K]eymaps" },
    { "<leader>sf", "<cmd>Telescope find_files<CR>", desc = "[S]earch [F]iles" },
    { "<leader>ss", "<cmd>Telescope builtin<CR>", desc = "[S]earch [S]elect Telescope" },
    { "<leader>sw", "<cmd>Telescope grep_string<CR>", desc = "[S]earch current [W]ord" },
    { "<leader>sg", "<cmd>Telescope live_grep<CR>", desc = "[S]earch by [G]rep" },
    { "<leader>sd", "<cmd>Telescope diagnostics<CR>", desc = "[S]earch [D]iagnostics" },
    { "<leader>sr", "<cmd>Telescope resume<CR>", desc = "[S]earch [R]esume" },
    { "<leader>s.", "<cmd>Telescope oldfiles<CR>", desc = '[S]earch Recent Files ("." for repeat)' },
    { "<leader><leader>", "<cmd>Telescope buffers<CR>", desc = "[ ] Find existing buffers" },
    { "<leader>/", search_current_buffer, desc = "[/] Fuzzily search in current buffer" },
    {
      "<leader>s/",
      function() require("telescope.builtin").live_grep({ grep_open_files = true, prompt_title = "Live Grep in Open Files" }) end,
      desc = "[S]earch [/] in Open Files",
    },
    {
      "<leader>sn",
      function() require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") }) end,
      desc = "[S]earch [N]eovim files",
    },
  },
  dependencies = {
    "nvim-lua/plenary.nvim",
    {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
      cond = function() return vim.fn.executable("make") == 1 end,
    },
    "nvim-telescope/telescope-ui-select.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  config = function()
    local telescope = require("telescope")
    telescope.setup({
      extensions = { ["ui-select"] = { require("telescope.themes").get_dropdown() } },
    })

    -- The fzf extension is a compiled library, so Telescope must also work when it was not built.
    pcall(telescope.load_extension, "fzf")
    pcall(telescope.load_extension, "ui-select")
  end,
}
