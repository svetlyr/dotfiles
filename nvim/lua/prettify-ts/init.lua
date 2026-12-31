--[[
Shows the hover of a TypeScript symbol with its expanded type above the normal text.

1. Ask the prettify-ts plugin inside tsserver for the type, and tsserver for its own short text.
2. When both have answered, build the type block.
3. Ask ts_ls for the normal hover and open one window with the block and that hover.

Without the plugin, without an answer or without anything to add, the normal hover opens instead.
An answer that arrives after the cursor moved is dropped.
]]
local render = require("prettify-ts.render")

local M = {}

local TSSERVER_COMMAND = "typescript.tsserverRequest"

-- The syntax server can leave out project types, so requests go to the semantic server.
local SEMANTIC_SERVER = 0

local PLUGIN_OPTIONS = {
  hidePrivateProperties = true,
  treatUnderscoreAsPrivate = true,
  maxDepth = 1,
  maxProperties = 1000,
  maxSubProperties = 10,
  maxUnionMembers = 15,
  maxFunctionSignatures = 5,
  skippedTypeNames = { "Array", "ArrayBuffer", "Buffer", "Date", "Element", "Error", "Map", "Number", "RegExp", "Set", "String", "Symbol" },
  unwrapArrays = true,
  unwrapFunctions = true,
  unwrapGenericArgumentsTypeNames = { "Promise", "Set", "Map", "Observable" },
}

local function get_client_or_nil()
  local client = vim.lsp.get_clients({ bufnr = 0, name = "ts_ls" })[1]
  if not client then return nil end

  local commands = vim.tbl_get(client.server_capabilities or {}, "executeCommandProvider", "commands")
  local is_supported = type(commands) == "table" and vim.list_contains(commands, TSSERVER_COMMAND)
  return is_supported and client or nil
end

local function get_cursor_place()
  local window = vim.api.nvim_get_current_win()
  return { window = window, buffer = vim.api.nvim_win_get_buf(window), cursor = vim.api.nvim_win_get_cursor(window) }
end

local function is_type_response(value) return type(value) == "table" and type(value.declaration) == "string" and type(value.name) == "string" and type(value.typeTree) == "table" end

local function request_tsserver(client, buffer, command, arguments, on_body)
  local params = { command = TSSERVER_COMMAND, arguments = { command, arguments, { executionTarget = SEMANTIC_SERVER } } }
  return client:request("workspace/executeCommand", params, function(request_error, result)
    if request_error then vim.lsp.log.error("prettify-ts: " .. command .. " request failed:", request_error.message) end
    local body = type(result) == "table" and result.body
    on_body(type(body) == "table" and body or {})
  end, buffer)
end

local function request_type(client, buffer, hover_params, on_answered)
  local position = hover_params.position
  local location = { file = hover_params.textDocument.uri, line = position.line + 1, offset = position.character + 1 }
  local prettify_trigger = { meta = "prettify-type-info-request", options = PLUGIN_OPTIONS }
  local prettify_arguments = vim.tbl_extend("force", location, { triggerCharacter = prettify_trigger })

  local pending_count = 2
  local response, quickinfo
  local function finish_request()
    pending_count = pending_count - 1
    if pending_count == 0 then on_answered(response, quickinfo) end
  end

  local function read_type(body)
    if is_type_response(body.__prettifyResponse) then response = body.__prettifyResponse end
    finish_request()
  end
  local function read_quickinfo(body)
    if type(body.displayString) == "string" then quickinfo = body.displayString end
    finish_request()
  end

  local is_type_requested = request_tsserver(client, buffer, "completionInfo", prettify_arguments, read_type)
  local are_both_requested = is_type_requested and request_tsserver(client, buffer, "quickinfo", location, read_quickinfo)
  if not are_both_requested then on_answered(nil, nil) end
end

local function build_block_or_nil(response, quickinfo)
  if not response or vim.list_contains(PLUGIN_OPTIONS.skippedTypeNames, response.name) then return nil end

  local is_built, block = pcall(render.build_block_or_nil, response, quickinfo)
  if is_built then return block end
  vim.lsp.log.error("prettify-ts: render failed:", block)
  return nil
end

local function build_block_lines(block)
  local lines = { "```typescript" }
  vim.list_extend(lines, vim.split(vim.trim(block.text), "\n", { plain = true }))
  lines[#lines + 1] = "```"
  if #block.limits > 0 then lines[#lines + 1] = "Expansion limited: " .. table.concat(block.limits, ", ") .. "." end
  return lines
end

local function build_hover_lines(result)
  local contents = type(result) == "table" and result.contents
  local lines = contents and vim.lsp.util.convert_input_to_markdown_lines(contents) or {}
  if #lines == 0 then return {} end
  return vim.list_extend({ "" }, lines)
end

local function open_window(lines) vim.lsp.util.open_floating_preview(lines, "markdown", { focus_id = "textDocument/hover" }) end

function M.hover()
  local client = get_client_or_nil()
  if not client then return vim.lsp.buf.hover() end

  local place = get_cursor_place()
  local hover_params = vim.lsp.util.make_position_params(place.window, client.offset_encoding)
  local function is_cursor_moved() return not vim.deep_equal(get_cursor_place(), place) end

  -- 1.
  request_type(client, place.buffer, hover_params, function(response, quickinfo)
    if is_cursor_moved() then return end

    -- 2.
    local block = build_block_or_nil(response, quickinfo)
    if not block then return vim.lsp.buf.hover() end
    local block_lines = build_block_lines(block)

    -- 3. This request goes last because ts_ls answers a hover with partial types while the project loads.
    local is_sent = client:request("textDocument/hover", hover_params, function(request_error, result)
      if is_cursor_moved() then return end
      if request_error then vim.lsp.log.error("prettify-ts: textDocument/hover failed:", request_error.message) end
      open_window(vim.list_extend(block_lines, build_hover_lines(result)))
    end, place.buffer)
    if not is_sent then open_window(block_lines) end
  end)
end

return M
