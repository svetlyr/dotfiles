-- Decides which type block the hover shows for an answer of the prettify-ts plugin.
local layout = require("prettify-ts.layout")
local type_text = require("prettify-ts.type-text")

local M = {}

local MAX_CHARACTERS = 20000
local DECLARATION_KEYWORDS = { "type", "const", "let", "var", "function" }

-- The block marks these limits at the place where members are missing, so they need no extra line.
local LIMITS_MARKED_IN_BLOCK = {
  ["object depth limit"] = true,
  ["property limit"] = true,
  ["union member limit"] = true,
  ["function signature limit"] = true,
  ["circular reference"] = true,
}

local function build_declaration(response)
  local is_function = vim.startswith(response.declaration, "function")
  if not is_function then return response.declaration, layout.lay_out(type_text.build(response.typeTree)) end

  local signature = type_text.build_declaration_or_nil(response.typeTree)
  if signature then return response.declaration, layout.lay_out(signature) end
  return "const " .. response.name .. ": ", layout.lay_out(type_text.build(response.typeTree))
end

local function get_unmarked_limits(response)
  local reasons = type(response.truncationReasons) == "table" and response.truncationReasons or {}
  return vim.tbl_filter(function(reason) return not LIMITS_MARKED_IN_BLOCK[reason] end, reasons)
end

local function starts_with_declaration_keyword(declaration)
  for _, keyword in ipairs(DECLARATION_KEYWORDS) do
    if declaration:find("^" .. keyword .. "%f[^A-Za-z0-9_]") then return true end
  end
  return false
end

local function strip_layout_and_qualifiers(text)
  local without_keyword = text:gsub("^[a-z]+%s", "", 1)
  local without_layout = without_keyword:gsub("[%s;]", "")
  local without_qualifiers = without_layout:gsub("%f[A-Za-z0-9_][A-Za-z_][A-Za-z0-9_]*%.", "")
  return without_qualifiers
end

local function is_in_quickinfo(declaration, laid_out_type, quickinfo)
  if not quickinfo or quickinfo == "" then return false end
  if not starts_with_declaration_keyword(declaration) then return false end
  return strip_layout_and_qualifiers(quickinfo):find(strip_layout_and_qualifiers(laid_out_type), 1, true) ~= nil
end

local function truncate(text)
  if vim.fn.strchars(text) <= MAX_CHARACTERS then return text end
  return vim.fn.strcharpart(text, 0, MAX_CHARACTERS) .. "..."
end

--- Returns `{ text, limits }`, where `limits` names the plugin limits that the text does not mark itself.
--- Returns nil when the normal hover already shows the same type.
function M.build_block_or_nil(response, quickinfo)
  local declaration, laid_out_type = build_declaration(response)
  local limits = get_unmarked_limits(response)

  local is_shown_by_hover = #limits == 0 and is_in_quickinfo(declaration, laid_out_type, quickinfo)
  if is_shown_by_hover then return nil end

  return { text = truncate(declaration .. laid_out_type), limits = limits }
end

return M
