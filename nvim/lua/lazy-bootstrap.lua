local LAZY_REPOSITORY_URL = "https://github.com/folke/lazy.nvim.git"

local lazy_path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

local is_installed = vim.uv.fs_stat(lazy_path) ~= nil
if not is_installed then
  local clone_output = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", LAZY_REPOSITORY_URL, lazy_path })
  if vim.v.shell_error ~= 0 then error("Error cloning lazy.nvim:\n" .. clone_output) end
end

vim.opt.rtp:prepend(lazy_path)
