local fn, cmd = vim.fn, vim.cmd
local o, g = vim.o, vim.g

local M = {}

function M.setup()
  cmd.highlight('clear')

  if fn.exists('syntax_on') then cmd.syntax('reset') end

  o.termguicolors = true
  g.colors_name = 'horizon'

  require('horizon.theme').set_highlights()

  -- VS Code colours a readonly name from the default library, like Function.name, as support.constant.
  -- A highlight group names only one modifier, so this marks each such token itself.
  vim.api.nvim_create_autocmd('LspTokenUpdate', {
    group = vim.api.nvim_create_augroup('horizon-support-constant', { clear = true }),
    callback = function(args)
      local token = args.data.token
      if not (token.modifiers.readonly and token.modifiers.defaultLibrary) then return end
      vim.lsp.semantic_tokens.highlight_token(token, args.buf, args.data.client_id, 'Type')
    end,
  })
end

return M
