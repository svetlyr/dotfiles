-- The prettify-ts plugin is not on npm, so it is built from its GitHub tag into this folder.
local PRETTIFY_ROOT = vim.fn.stdpath("data") .. "/prettify-ts"
local PRETTIFY_PLUGIN = "@prettify-ts/typescript-plugin"

local function is_prettify_installed() return vim.uv.fs_stat(PRETTIFY_ROOT .. "/node_modules/" .. PRETTIFY_PLUGIN .. "/out/index.js") ~= nil end

local function map_prettified_hover(event)
  local client = vim.lsp.get_client_by_id(event.data.client_id)
  if not client or client.name ~= "ts_ls" then return end

  vim.keymap.set("n", "K", function() require("prettify-ts").hover() end, { buf = event.buf, desc = "LSP: Hover with prettified type" })
end

local function enable_prettified_hover()
  vim.lsp.config("ts_ls", { init_options = { plugins = { { name = PRETTIFY_PLUGIN, location = PRETTIFY_ROOT } } } })

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("prettify-ts-hover", { clear = true }),
    callback = map_prettified_hover,
  })
end

-- Homebrew's TypeScript has no tsserver.js since version 7, so ts_ls depends on the TypeScript of the project.
-- It fails with an error message when the project has none, for example a repository with a few loose scripts.
local function is_tsserver_installed(root)
  for folder in vim.fs.parents(root .. "/package.json") do
    if vim.uv.fs_stat(folder .. "/node_modules/typescript/lib/tsserver.js") then return true end
  end
  return false
end

local function limit_ts_ls_to_typescript_projects()
  local find_root = vim.lsp.config.ts_ls.root_dir --[[@as fun(buffer: integer, on_root: fun(root: string))]]
  local function find_typescript_root(buffer, on_root)
    find_root(buffer, function(root)
      if is_tsserver_installed(root) then on_root(root) end
    end)
  end

  vim.lsp.config("ts_ls", { root_dir = find_typescript_root })
end

local function toggle_inlay_hints() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end

local function map_keys()
  -- Neovim has its own longer keys such as `grr`. Without `nowait`, `gr` waits for a third key.
  local function map(lhs, rhs, desc, mode) vim.keymap.set(mode or "n", lhs, rhs, { desc = "LSP: " .. desc, nowait = true }) end

  map("gd", "<cmd>Telescope lsp_definitions<CR>", "[G]oto [D]efinition")
  map("gr", "<cmd>Telescope lsp_references<CR>", "[G]oto [R]eferences")
  map("gI", "<cmd>Telescope lsp_implementations<CR>", "[G]oto [I]mplementation")
  map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
  map("<leader>D", "<cmd>Telescope lsp_type_definitions<CR>", "Type [D]efinition")
  map("<leader>ds", "<cmd>Telescope lsp_document_symbols<CR>", "[D]ocument [S]ymbols")
  map("<leader>ws", "<cmd>Telescope lsp_dynamic_workspace_symbols<CR>", "[W]orkspace [S]ymbols")
  map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
  map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction", { "n", "x" })
  map("<leader>th", toggle_inlay_hints, "[T]oggle Inlay [H]ints")
end

return {
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks", "snacks%.Config" } },
      },
    },
  },
  { "j-hui/fidget.nvim", event = "LspAttach", opts = {} },
  -- Mason loads at startup because it puts its bin folder on PATH, where lua_ls, stylua and markdownlint are installed.
  { "williamboman/mason.nvim", opts = {} },
  {
    "neovim/nvim-lspconfig",
    config = function()
      vim.lsp.config("lua_ls", { settings = { Lua = { completion = { callSnippet = "Replace" } } } })
      limit_ts_ls_to_typescript_projects()
      if is_prettify_installed() then enable_prettified_hover() end
      vim.lsp.enable({ "lua_ls", "ts_ls", "biome" })

      map_keys()
    end,
  },
}
