local PARSERS = { "bash", "diff", "fish", "html", "ini", "javascript", "json", "luadoc", "matlab", "python", "tsx", "typescript", "xml" }

local function start_highlighting(event)
  local is_started = pcall(vim.treesitter.start, event.buf)
  if is_started then vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
end

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      once = true,
      callback = function() require("nvim-treesitter").install(PARSERS) end,
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
      callback = start_highlighting,
    })
  end,
}
