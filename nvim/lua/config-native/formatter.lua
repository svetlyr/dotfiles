-- Formats, sorts imports, adds `type` to type imports and applies the other safe fixes of the project's Biome rules.
-- ts_ls must not step in for projects without Biome, because its style matches none of them.
local BIOME = { "biome-check", lsp_format = "never" }

return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  keys = {
    { "<leader>f", function() require("conform").format({ async = true }) end, mode = "", desc = "[F]ormat buffer" },
  },
  opts = {
    notify_on_error = false,
    notify_no_formatters = false,
    default_format_opts = { lsp_format = "fallback" },
    -- The first Biome run in a project can take more than half a second.
    format_on_save = { timeout_ms = 2000 },
    formatters = { ["biome-check"] = { require_cwd = true } },
    formatters_by_ft = {
      lua = { "stylua" },
      css = BIOME,
      javascript = BIOME,
      javascriptreact = BIOME,
      json = BIOME,
      jsonc = BIOME,
      typescript = BIOME,
      typescriptreact = BIOME,
    },
  },
}
