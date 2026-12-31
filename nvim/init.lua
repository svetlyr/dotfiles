vim.loader.enable()

require("options")
require("autocmds")

vim.o.background = "dark"
vim.cmd.colorscheme("horizon")

require("keymaps")
require("lazy-bootstrap")
require("lazy-init")
