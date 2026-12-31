--[[
Turns one line of type text into the lines shown in the hover:
module paths get shorter, every member gets its own indented line, and the
comments that mark left out members become plain text such as "... 3 more".
]]
local scan = require("prettify-ts.scan")

local M = {}

local INDENT_WIDTH = 4
local MODULE_FOLDER = "node_modules/"
local IMPORT_PREFIX = "typeof import("

local function strip_module_folder(literal)
  local _, folder_end = literal:find(MODULE_FOLDER, 1, true)
  if not folder_end then return literal end
  return '"' .. literal:sub(folder_end + 1)
end

local function shorten_module_paths(text)
  if not text:find(MODULE_FOLDER, 1, true) then return text end

  local pieces = {}
  local position = 1
  for _, token in ipairs(scan.tokenize(text)) do
    local preceding_text = text:sub(math.max(1, position - #IMPORT_PREFIX), position - 1)
    local is_import_path = vim.startswith(token, '"') and preceding_text == IMPORT_PREFIX
    pieces[#pieces + 1] = is_import_path and strip_module_folder(token) or token
    position = position + #token
  end
  return table.concat(pieces)
end

local function skip_spaces(tokens, index)
  while tokens[index] and scan.is_space(tokens[index]) do
    index = index + 1
  end
  return index
end

--- Returns the text of an object without members and the index of its closing brace,
--- or nil when the object that opens at `index` has members.
local function read_empty_object_or_nil(tokens, index)
  local first_index = skip_spaces(tokens, index + 1)
  local first_token = tokens[first_index]
  if first_token == "}" then return "{}", first_index end
  if not first_token or not scan.is_comment(first_token) then return nil end

  local second_index = skip_spaces(tokens, first_index + 1)
  if tokens[second_index] == "}" then return "{ " .. first_token .. " }", second_index end
  return nil
end

local function break_lines(text)
  local tokens = scan.tokenize(text)
  local lines = {}
  local line = ""
  local depth = 0

  local function write(piece)
    if line == "" then line = string.rep(" ", depth * INDENT_WIDTH) end
    line = line .. piece
  end
  local function end_line()
    local trimmed_line = line:gsub("%s+$", "")
    if trimmed_line ~= "" then lines[#lines + 1] = trimmed_line end
    line = ""
  end

  local index = 1
  while index <= #tokens do
    local token = tokens[index]
    if token == "{" then
      local empty_object, closing_index = read_empty_object_or_nil(tokens, index)
      write(empty_object or "{")
      if closing_index then
        index = closing_index
      else
        depth = depth + 1
        end_line()
      end
    elseif token == "}" then
      depth = math.max(0, depth - 1)
      end_line()
      write("}")
    elseif token == ";" then
      write(";")
      end_line()
    elseif not scan.is_space(token) then
      write(token)
    elseif line ~= "" and line:sub(-1) ~= " " then
      write(" ")
    end
    index = index + 1
  end
  end_line()

  return table.concat(lines, "\n") .. "\n"
end

local function build_marker(comment, previous_char)
  local union_count = comment:match("^/%* | %.%.%. (%d+) more %*/$")
  if union_count then return "| ... " .. union_count .. " more" end

  local member_count = comment:match("^/%* %.%.%. (%d+) more %*/$")
  if member_count and previous_char == "{" then return "... " .. member_count .. " more" end
  if member_count and previous_char == ";" then return "... " .. member_count .. " more;" end
  return comment
end

local function replace_omitted_comments(text)
  local pieces = {}
  local previous_char = ""
  for _, token in ipairs(scan.tokenize(text)) do
    local piece = scan.is_comment(token) and build_marker(token, previous_char) or token
    pieces[#pieces + 1] = piece
    previous_char = piece:match("(%S)%s*$") or previous_char
  end
  return table.concat(pieces)
end

function M.lay_out(type_text) return replace_omitted_comments(break_lines(shorten_module_paths(type_text))) end

return M
