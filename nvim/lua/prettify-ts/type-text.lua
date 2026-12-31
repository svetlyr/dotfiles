--[[
Turns a type tree of the prettify-ts plugin into one line of TypeScript.
Every kind of tree has one build function, chosen in BUILDERS.
The tree comes from JSON, so a missing value is nil, vim.NIL, false, 0 or an empty string.
]]
local scan = require("prettify-ts.scan")

local M = {}

local ARROW_SEPARATOR = " => "
local COLON_SEPARATOR = ": "

-- JavaScript prints a numeric key without quotes only up to Number.MAX_SAFE_INTEGER.
local MAX_SAFE_INTEGER = 9007199254740991

local TYPE_OPERATORS = { "keyof", "readonly", "unique", "infer" }
local DEPTH_CHANGES = { ["("] = 1, ["["] = 1, ["{"] = 1, ["<"] = 1, [")"] = -1, ["]"] = -1, ["}"] = -1, [">"] = -1 }
local TOKENS_GROUPED_IN_UNION = { ["=>"] = true, ["?"] = true }
local TOKENS_GROUPED_IN_ARRAY = { ["=>"] = true, ["?"] = true, ["|"] = true, ["&"] = true }

local build_type

-- =============================================================================
-- TREE VALUES
-- =============================================================================

local function is_present(value) return value ~= nil and value ~= vim.NIL and value ~= false and value ~= 0 and value ~= "" end

local function to_list(value) return type(value) == "table" and value or {} end

local function join(values, build, separator) return table.concat(vim.tbl_map(build, to_list(values)), separator) end

local function build_omitted_marker(count, prefix)
  local is_omitted = type(count) == "number" and count > 0
  if not is_omitted then return "" end
  return " /* " .. (prefix or "") .. "... " .. count .. " more */"
end

-- =============================================================================
-- PARENTHESES
-- =============================================================================

local function has_top_level_token(text, searched_tokens)
  local depth = 0
  for _, token in ipairs(scan.tokenize(text)) do
    if depth == 0 and searched_tokens[token] then return true end
    depth = depth + (DEPTH_CHANGES[token] or 0)
  end
  return false
end

local function starts_with_type_operator(text)
  for _, operator in ipairs(TYPE_OPERATORS) do
    if text:find("^" .. operator .. "%s") then return true end
  end
  return false
end

local function is_named(tree) return tree.kind == "reference" or tree.kind == "primitive" end

local function is_grouped_in_union(tree, text)
  if tree.kind == "function" then return #to_list(tree.signatures) == 1 end
  return is_named(tree) and has_top_level_token(text, TOKENS_GROUPED_IN_UNION)
end

local function is_grouped_in_array(tree, text)
  if tree.kind == "union" or tree.kind == "function" then return true end
  if tree.kind == "array" or tree.kind == "tuple" then return is_present(tree.readonly) end
  return is_named(tree) and (starts_with_type_operator(text) or has_top_level_token(text, TOKENS_GROUPED_IN_ARRAY))
end

-- =============================================================================
-- SIGNATURES
-- =============================================================================

local function build_type_parameter(parameter)
  local modifiers = to_list(parameter.modifiers)
  local text = parameter.name
  if #modifiers > 0 then text = table.concat(modifiers, " ") .. " " .. text end
  if is_present(parameter.constraint) then text = text .. " extends " .. build_type(parameter.constraint) end
  if is_present(parameter.default) then text = text .. " = " .. build_type(parameter.default) end
  return text
end

local function build_parameter(parameter)
  local rest = is_present(parameter.isRestParameter) and "..." or ""
  local optional = is_present(parameter.optional) and "?" or ""
  return rest .. parameter.name .. optional .. ": " .. build_type(parameter.type)
end

local function build_result(signature)
  local predicate = signature.predicate
  if not is_present(predicate) then return build_type(signature.returnType) end

  local asserts = is_present(predicate.asserts) and "asserts " or ""
  local narrowed_type = is_present(predicate.type) and " is " .. build_type(predicate.type) or ""
  return asserts .. predicate.parameter .. narrowed_type
end

local function build_signature(signature, result_separator)
  local type_parameters = join(signature.typeParameters, build_type_parameter, ", ")
  if type_parameters ~= "" then type_parameters = "<" .. type_parameters .. ">" end

  return type_parameters .. "(" .. join(signature.parameters, build_parameter, ", ") .. ")" .. result_separator .. build_result(signature)
end

local function build_construct_keyword(signature) return is_present(signature.construct) and "new " or "" end

local function build_signature_member(signature) return build_construct_keyword(signature) .. build_signature(signature, COLON_SEPARATOR) .. ";" end

-- =============================================================================
-- KINDS
-- =============================================================================

local function is_boolean_literal(tree) return tree.kind == "primitive" and (tree.typeName == "true" or tree.typeName == "false") end

local function merge_boolean_literals(members)
  local literals = vim.tbl_filter(is_boolean_literal, members)
  if #literals ~= 2 then return members end

  local merged = {}
  for _, member in ipairs(members) do
    if member == literals[1] then
      merged[#merged + 1] = { kind = "primitive", typeName = "boolean" }
    elseif member ~= literals[2] then
      merged[#merged + 1] = member
    end
  end
  return merged
end

local function build_union_member(member)
  local text = build_type(member)
  if is_grouped_in_union(member, text) then return "(" .. text .. ")" end
  return text
end

local function build_union(tree)
  local members = merge_boolean_literals(to_list(tree.types))
  return join(members, build_union_member, " | ") .. build_omitted_marker(tree.excessMembers, "| ")
end

local function build_property_name(property)
  local name = property.name
  local is_identifier = name:find("^[A-Za-z_$][A-Za-z0-9_$]*$") ~= nil
  local is_integer = name == "0" or name:find("^[1-9][0-9]*$") ~= nil

  if is_present(property.computed) or is_identifier then return name end
  if is_integer and tonumber(name) <= MAX_SAFE_INTEGER then return name end
  return vim.json.encode(name)
end

local function build_property(property)
  local readonly = is_present(property.readonly) and "readonly " or ""
  local optional = is_present(property.optional) and "?" or ""
  return readonly .. build_property_name(property) .. optional .. ": " .. build_type(property.type) .. ";"
end

local function build_object(tree)
  local members = vim.tbl_map(build_signature_member, to_list(tree.signatures))
  vim.list_extend(members, vim.tbl_map(build_property, to_list(tree.properties)))

  local omitted_marker = vim.trim(build_omitted_marker(tree.excessProperties) .. build_omitted_marker(tree.excessSignatures))
  if omitted_marker ~= "" then members[#members + 1] = omitted_marker end

  if #members == 0 then return "{}" end
  return "{ " .. table.concat(members, " ") .. " }"
end

local function build_tuple_element(element)
  local text = build_type(element.type)
  local rest = is_present(element.rest) and "..." or ""
  local optional = is_present(element.optional) and "?" or ""
  if is_present(element.name) then return rest .. element.name .. optional .. ": " .. text end

  local is_grouped = optional ~= "" and (element.type.kind == "union" or element.type.kind == "function")
  if is_grouped then text = "(" .. text .. ")" end
  return rest .. text .. optional
end

local function build_tuple(tree)
  local readonly = is_present(tree.readonly) and "readonly " or ""
  return readonly .. "[" .. join(tree.elements, build_tuple_element, ", ") .. "]"
end

local function build_array(tree)
  local readonly = is_present(tree.readonly) and "readonly " or ""
  local text = build_type(tree.elementType)
  if is_grouped_in_array(tree.elementType, text) then text = "(" .. text .. ")" end
  return readonly .. text .. "[]"
end

local function build_function(tree)
  local signatures = to_list(tree.signatures)
  local omitted_marker = build_omitted_marker(tree.excessSignatures)
  if #signatures == 1 then return build_construct_keyword(signatures[1]) .. build_signature(signatures[1], ARROW_SEPARATOR) .. omitted_marker end
  return "{ " .. join(signatures, build_signature_member, " ") .. omitted_marker .. " }"
end

local function build_generic(tree) return tree.typeName .. "<" .. join(tree.arguments, build_type, ", ") .. ">" end

local BUILDERS = {
  union = build_union,
  object = build_object,
  tuple = build_tuple,
  array = build_array,
  ["function"] = build_function,
  generic = build_generic,
  enum = function(tree) return tree.member end,
}

function build_type(tree)
  local build = BUILDERS[tree.kind]
  if not build then return tree.typeName end
  return build(tree)
end

-- =============================================================================
-- ENTRY
-- =============================================================================

M.build = build_type

--- Builds the text that follows the name in `function name(…): …`.
--- Returns nil when the tree is not a function with exactly one signature.
function M.build_declaration_or_nil(tree)
  local signatures = to_list(tree.signatures)
  if tree.kind ~= "function" or #signatures ~= 1 then return nil end
  return build_signature(signatures[1], COLON_SEPARATOR) .. build_omitted_marker(tree.excessSignatures)
end

return M
