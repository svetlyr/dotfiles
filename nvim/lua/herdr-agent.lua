--[[
Writes into the prompt of the coding agent that works next to this Neovim, through the `herdr` command.
The agent in the same tab wins, then the only agent of the workspace, otherwise the user picks one.
]]
local M = {}

local COMMAND_TIMEOUT_MS = 10000

local function show_error(message) vim.notify(message, vim.log.levels.ERROR, { title = "herdr" }) end

--- Returns the decoded `result` of the answer, or shows the error and returns nil.
local function run_or_nil(arguments)
  local command = vim.list_extend({ "herdr" }, arguments)
  local completed = vim.system(command, { text = true, timeout = COMMAND_TIMEOUT_MS }):wait()
  local is_decoded, answer = pcall(vim.json.decode, completed.stdout)
  if completed.code == 0 then return is_decoded and answer.result or {} end

  local message = is_decoded and vim.tbl_get(answer, "error", "message")
  show_error(message or ("herdr exited with code " .. completed.code))
  return nil
end

local function is_in_workspace(agent)
  local workspace_id = vim.env.HERDR_WORKSPACE_ID
  return not workspace_id or agent.workspace_id == workspace_id
end

local function is_in_tab(agent) return agent.tab_id == vim.env.HERDR_TAB_ID end

local function find_current_agent_or_nil(agents)
  local tab_agents = vim.tbl_filter(is_in_tab, agents)
  if #tab_agents == 1 then return tab_agents[1] end
  if #agents == 1 then return agents[1] end
  return nil
end

local function describe_agent(agent) return ("%s · %s · %s"):format(agent.agent, agent.agent_status, vim.fs.basename(agent.cwd)) end

--- Calls `on_agent(pane_id)` with the agent to write to.
--- An agent that shows a question or a permission request is refused, because keys would answer it.
function M.with_agent(on_agent)
  if vim.fn.executable("herdr") == 0 then return show_error("The herdr command was not found") end

  local listed = run_or_nil({ "agent", "list" })
  if not listed then return end
  local agents = vim.tbl_filter(is_in_workspace, listed.agents)
  if #agents == 0 then return show_error("No agent runs in this herdr workspace") end

  local function use(agent)
    if not agent then return end
    if agent.agent_status == "blocked" then return show_error("The agent waits for your answer, reply to it first") end
    on_agent(agent.pane_id)
  end

  local current_agent = find_current_agent_or_nil(agents)
  if current_agent then return use(current_agent) end
  vim.ui.select(agents, { prompt = "Agent", format_item = describe_agent }, use)
end

--- Adds `text` to the prompt without sending it.
function M.type_text(pane_id, text) run_or_nil({ "pane", "send-text", pane_id, text }) end

--- Sends what the prompt contains.
function M.submit(pane_id) run_or_nil({ "agent", "send-keys", pane_id, "enter" }) end

return M
