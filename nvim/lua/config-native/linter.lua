-- LSP hover windows are markdown buffers that cannot be modified, and warnings there are only noise.
local function lint_buffer()
  if vim.bo.modifiable then require("lint").try_lint() end
end

return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    require("lint").linters_by_ft = { markdown = { "markdownlint" } }

    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("lint", { clear = true }),
      callback = lint_buffer,
    })
  end,
}
