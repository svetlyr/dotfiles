local EMOJI_ICONS = {
  cmd = "⌘",
  config = "🛠",
  event = "📅",
  ft = "📂",
  init = "⚙",
  keys = "🗝",
  plugin = "🔌",
  runtime = "💻",
  require = "🌙",
  source = "📄",
  start = "🚀",
  task = "📌",
  lazy = "💤 ",
}

require("lazy").setup({
  {
    import = "config-vscode",
    cond = function() return vim.g.vscode end,
  },
  {
    import = "config-native",
    cond = function() return not vim.g.vscode end,
  },
  { import = "plugins" },
}, {
  change_detection = { notify = false },
  performance = {
    rtp = { disabled_plugins = { "gzip", "matchit", "tarPlugin", "tohtml", "tutor", "zipPlugin" } },
  },
  ui = {
    icons = vim.g.vscode and EMOJI_ICONS or {},
  },
})
