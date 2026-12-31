local function go_to_hunk(direction, diff_motion)
  if vim.wo.diff then return vim.cmd.normal({ diff_motion, bang = true }) end
  require("gitsigns").nav_hunk(direction)
end

local function get_selected_lines() return { vim.fn.line("."), vim.fn.line("v") } end

local function map_keys(buffer)
  local gitsigns = require("gitsigns")
  local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buf = buffer, desc = desc }) end

  map("n", "]c", function() go_to_hunk("next", "]c") end, "Jump to next git [c]hange")
  map("n", "[c", function() go_to_hunk("prev", "[c") end, "Jump to previous git [c]hange")

  map("v", "<leader>hs", function() gitsigns.stage_hunk(get_selected_lines()) end, "stage git hunk")
  map("v", "<leader>hr", function() gitsigns.reset_hunk(get_selected_lines()) end, "reset git hunk")

  map("n", "<leader>hs", gitsigns.stage_hunk, "git [s]tage hunk")
  map("n", "<leader>hr", gitsigns.reset_hunk, "git [r]eset hunk")
  map("n", "<leader>hS", gitsigns.stage_buffer, "git [S]tage buffer")
  map("n", "<leader>hu", gitsigns.stage_hunk, "git [u]ndo stage hunk")
  map("n", "<leader>hR", gitsigns.reset_buffer, "git [R]eset buffer")
  map("n", "<leader>hp", gitsigns.preview_hunk, "git [p]review hunk")
  map("n", "<leader>hb", gitsigns.blame_line, "git [b]lame line")
  map("n", "<leader>hd", gitsigns.diffthis, "git [d]iff against index")
  map("n", "<leader>hD", function() gitsigns.diffthis("@") end, "git [D]iff against last commit")

  map("n", "<leader>tb", gitsigns.toggle_current_line_blame, "[T]oggle git show [b]lame line")
  map("n", "<leader>tD", gitsigns.preview_hunk_inline, "[T]oggle git show [D]eleted")
end

return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    signs = {
      add = { text = "+" },
      change = { text = "~" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
    },
    on_attach = map_keys,
  },
}
