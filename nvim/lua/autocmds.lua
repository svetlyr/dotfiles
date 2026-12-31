local function disable_scrolloff_in_float()
  local is_floating = vim.api.nvim_win_get_config(0).relative ~= ""
  if is_floating then vim.wo.scrolloff = 0 end
end

if vim.g.vscode then
  -- NOTE: Potential fix for ghost text
  vim.api.nvim_create_autocmd("CursorHold", {
    pattern = "*",
    command = "silent! mode",
  })
else
  vim.api.nvim_create_autocmd("TextYankPost", {
    desc = "Highlight when yanking (copying) text",
    group = vim.api.nvim_create_augroup("yank-highlight", { clear = true }),
    callback = function() vim.hl.hl_op() end,
  })

  vim.api.nvim_create_autocmd("WinEnter", {
    desc = "Disable scrolloff in floating windows",
    group = vim.api.nvim_create_augroup("float-scrolloff", { clear = true }),
    callback = disable_scrolloff_in_float,
  })
end
