-- Comments on a codediff view, written straight into the prompt of the coding agent.
local codediff = require("codediff")
local herdr_agent = require("herdr-agent")

local COMMENT_TYPES = { "Note", "Suggestion", "Issue", "Praise" }

local M = {}

local function build_line_range()
  local cursor_line, selection_line = vim.fn.line("."), vim.fn.line("v")
  if cursor_line == selection_line then return tostring(cursor_line) end
  return math.min(cursor_line, selection_line) .. "-" .. math.max(cursor_line, selection_line)
end

local function build_location(session)
  local buffer = vim.api.nvim_get_current_buf()
  local is_file_list = session.explorer and buffer == session.explorer.bufnr
  local is_old_version = buffer == session.original.bufnr
  local pane = is_old_version and session.original or session.modified

  local location = is_file_list and pane.path or pane.path .. ":" .. build_line_range()
  local version = is_old_version and " (old version)" or ""
  local commit = session.mode == "history" and " in commit " .. session.modified.revision:sub(1, 8) or ""
  return "`" .. location .. "`" .. version .. commit
end

local function leave_visual_mode()
  if vim.fn.mode():find("^[vV\22]") then vim.cmd.normal({ "\27", bang = true }) end
end

--- Asks for a comment on `location`. Calls `on_comment(comment_type, comment)` unless the user cancels.
local function ask_comment(location, on_comment)
  local type_index = 1
  local function build_title() return COMMENT_TYPES[type_index] .. " (Tab) " .. location end
  local function switch_type(window)
    type_index = type_index % #COMMENT_TYPES + 1
    window:set_title(build_title())
  end
  local function confirm(comment)
    if not comment or comment == "" then return end
    on_comment(COMMENT_TYPES[type_index], comment)
  end

  Snacks.input({
    prompt = build_title(),
    win = { keys = { i_tab = { "<Tab>", switch_type, mode = { "i", "n" }, expr = false } } },
  }, confirm)
end

local function add_comment()
  local location = build_location(codediff.get_session())
  leave_visual_mode()

  herdr_agent.with_agent(function(pane_id)
    local function type_comment(comment_type, comment)
      local text = ("[%s] %s: %s\n"):format(comment_type:upper(), location, comment)
      herdr_agent.type_text(pane_id, text)
    end
    ask_comment(location, type_comment)
  end)
end

local function send_comments() herdr_agent.with_agent(herdr_agent.submit) end

--- Maps `i` to comment and `S` to send, in the diff and in the file list of `tabpage`.
function M.map_keys(tabpage)
  codediff.set_keymap(tabpage, "n", "i", add_comment, { desc = "Comment for the agent" })
  -- Waiting for a second key keeps text objects such as `ih` usable in a selection.
  codediff.set_keymap(tabpage, "x", "i", add_comment, { desc = "Comment for the agent", nowait = false })
  codediff.set_keymap(tabpage, "n", "S", send_comments, { desc = "Send the comments to the agent" })
end

return M
