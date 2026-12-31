local o = vim.o
local opt = vim.opt

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

o.tabstop = 4
o.shiftwidth = 0

o.smartcase = true
o.ignorecase = true

o.showmode = false

o.timeoutlen = 200

o.signcolumn = "yes"

o.virtualedit = "onemore"

o.guicursor = "n:hor100,i:ver1"

opt.shortmess:append("c")
opt.iskeyword:append("-,#")
opt.whichwrap:append("<,>,[,],h,l")

-- Schedule the setting after `UiEnter` because it can increase startup-time.
vim.schedule(function() o.clipboard = "unnamedplus" end)

if vim.g.vscode then
  o.list = false
  o.swapfile = false
  o.cursorline = false

  o.number = false
  o.relativenumber = false

  o.updatetime = 1000
else
  o.wrap = true
  o.smoothscroll = true

  o.number = true
  o.relativenumber = true

  o.mouse = "a"

  o.breakindent = true

  o.undofile = true

  o.updatetime = 250

  o.splitright = true
  o.splitbelow = true

  o.list = true
  opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

  o.inccommand = "split"

  o.cursorline = true

  o.scrolloff = 10
end
