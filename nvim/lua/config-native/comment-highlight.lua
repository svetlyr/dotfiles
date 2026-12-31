return {
  "folke/todo-comments.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = { signs = false },
  config = function(_, opts)
    require("todo-comments").setup(opts)

    -- TODO: revisit after a plugin update, https://github.com/folke/todo-comments.nvim/issues/408
    -- The plugin starts highlighting only for a new window.
    -- Without this, a file opened in a window that already showed another file can stay plain.
    vim.api.nvim_create_autocmd("BufWinEnter", {
      desc = "Highlight todo comments in a reused window",
      group = vim.api.nvim_create_augroup("todo-comments-refresh", { clear = true }),
      callback = function() require("todo-comments.highlight").update() end,
    })
  end,
}
