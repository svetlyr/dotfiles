--[[
Splits TypeScript type text into tokens.
A string literal, a block comment and the arrow of a function type are one token each.
Every other character is a token of its own, so joined tokens give the same text back.
]]
local M = {}

local QUOTES = { ["'"] = true, ['"'] = true, ["`"] = true }
local BRACE_DEPTH_CHANGES = { ["{"] = 1, ["}"] = -1 }

local find_literal_end

local function find_placeholder_end(text, index)
  local depth = 1
  while index <= #text and depth > 0 do
    local char = text:sub(index, index)
    if QUOTES[char] then
      index = find_literal_end(text, index)
    else
      depth = depth + (BRACE_DEPTH_CHANGES[char] or 0)
      index = index + 1
    end
  end
  return index
end

function find_literal_end(text, index)
  local quote = text:sub(index, index)
  index = index + 1

  while index <= #text do
    local char = text:sub(index, index)
    local is_placeholder = quote == "`" and text:sub(index, index + 1) == "${"

    if char == quote then return index + 1 end
    if char == "\\" then
      index = index + 2
    elseif is_placeholder then
      index = find_placeholder_end(text, index + 2)
    else
      index = index + 1
    end
  end
  return index
end

local function find_comment_end(text, index)
  local closing_index = text:find("*/", index + 2, true)
  return closing_index and closing_index + 2 or #text + 1
end

local function find_token_end(text, index)
  local pair = text:sub(index, index + 1)
  if QUOTES[pair:sub(1, 1)] then return find_literal_end(text, index) end
  if pair == "/*" then return find_comment_end(text, index) end
  if pair == "=>" then return index + 2 end
  return index + 1
end

function M.tokenize(text)
  local tokens = {}
  local index = 1
  while index <= #text do
    local next_index = find_token_end(text, index)
    tokens[#tokens + 1] = text:sub(index, next_index - 1)
    index = next_index
  end
  return tokens
end

function M.is_comment(token) return vim.startswith(token, "/*") end

function M.is_space(token) return token:find("^%s$") ~= nil end

return M
