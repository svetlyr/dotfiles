local keymap = vim.keymap.set
local opts = { silent = true }

-- Stops the wheel at the last line instead of scrolling into empty rows.
local function get_wheel_down_keys()
  local window = vim.fn.getmousepos().winid
  local has_lines_below = vim.fn.line("w$", window) < vim.fn.line("$", window)
  return has_lines_below and "<ScrollWheelDown>" or ""
end

keymap("v", "<", "<gv", opts)
keymap("v", ">", ">gv", opts)
keymap("v", "p", "P", opts)
keymap("n", "<C-s>", ":write<CR>", opts)
keymap("n", "<Esc>", "<cmd>nohlsearch<CR>")

keymap("n", "oo", "m`o<Esc>``", opts)
keymap("n", "OO", "m`O<Esc>``", opts)

-- TODO: fix vscode cursor postition to the start of selection
keymap("v", "ygc", function() vim.api.nvim_feedkeys("ygvgc", "x", false) end, opts)

if vim.g.vscode then
  local code = require("vscode")

  keymap("n", "<Tab>", ":Tabnext<CR>", opts)
  keymap("n", "<S-Tab>", ":Tabprev<CR>", opts)

  keymap({ "n", "x" }, "<C-k>", function() code.action("workbench.action.navigateUp") end, opts)
  keymap({ "n", "x" }, "<C-j>", function() code.action("workbench.action.navigateDown") end, opts)
  keymap({ "n", "x" }, "<C-h>", function() code.action("workbench.action.navigateLeft") end, opts)
  keymap({ "n", "x" }, "<C-l>", function() code.action("workbench.action.navigateRight") end, opts)

  keymap("n", "<leader>", function() code.action("whichkey.show", opts) end, opts)
else
  keymap("i", "jk", "<Esc>", opts)
  keymap({ "n", "i", "x" }, "<D-s>", "<cmd>write<CR>")
  keymap("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

  keymap("n", "<C-h>", "<C-w>h", { desc = "Move focus to the left window" })
  keymap("n", "<C-l>", "<C-w>l", { desc = "Move focus to the right window" })
  keymap("n", "<C-j>", "<C-w>j", { desc = "Move focus to the lower window" })
  keymap("n", "<C-k>", "<C-w>k", { desc = "Move focus to the upper window" })

  keymap({ "n", "x" }, "j", "gj", opts)
  keymap({ "n", "x" }, "k", "gk", opts)

  keymap("n", "<S-l>", ":bnext<CR>", opts)
  keymap("n", "<S-h>", ":bprevious<CR>", opts)

  keymap("n", "<Tab>", ":bnext<CR>", opts)
  keymap("n", "<S-Tab>", ":bprevious<CR>", opts)

  keymap({ "n", "x", "i" }, "<ScrollWheelDown>", get_wheel_down_keys, { expr = true })

  keymap("n", "<C-Up>", ":resize -2<CR>", opts)
  keymap("n", "<C-Down>", ":resize +2<CR>", opts)
  keymap("n", "<C-Left>", ":vertical resize -2<CR>", opts)
  keymap("n", "<C-Right>", ":vertical resize +2<CR>", opts)
end
