return {
  "coder/claudecode.nvim",
  event = "VeryLazy",
  opts = { terminal = { provider = "none" } },
  keys = {
    { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "[A]dd current [B]uffer to Claude" },
    { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "[S]end selection to Claude" },
    { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "[A]ccept Claude diff" },
    { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "[D]eny Claude diff" },
  },
}
