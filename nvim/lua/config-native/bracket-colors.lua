return {
  "HiPhish/rainbow-delimiters.nvim",
  main = "rainbow-delimiters.setup",
  opts = {
    -- VS Code colours bracket pairs by nesting level, cycling through three colours.
    highlight = { "RainbowDelimiterYellow", "RainbowDelimiterViolet", "RainbowDelimiterBlue" },
    -- In the markdown of a hover window it makes the window open one line tall.
    condition = function(bufnr) return vim.bo[bufnr].buftype == "" end,
    -- The plugin's Vimscript query fails with the current vim parser, also for Vimscript inside Lua files.
    -- A query name that does not exist makes the plugin skip the language.
    query = { vim = "disabled" },
  },
}
