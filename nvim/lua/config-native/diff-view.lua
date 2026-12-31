local FOLDED_DIRECTORIES = { [".ai-factory"] = true, [".claude"] = true }

local DIFF_COLORS = vim.api.nvim_create_namespace("diff-colors")
vim.api.nvim_set_hl(DIFF_COLORS, "Comment", { link = "DiffComment" })

local function is_in_diff() return require("codediff").get_session() ~= nil end

local function find_diff_tabpage_or_nil()
  for _, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
    if require("codediff").get_session(tabpage) then return tabpage end
  end
end

local function show_diff()
  vim.cmd.stopinsert()

  local diff_tabpage = find_diff_tabpage_or_nil()
  if diff_tabpage then return vim.api.nvim_set_current_tabpage(diff_tabpage) end

  vim.cmd.CodeDiff()
end

local function toggle_diff()
  if is_in_diff() then return vim.cmd.tabprevious() end
  show_diff()
end

-- codediff has no option for this, so it reaches into the tree of the file list.
local function fold_directories(tabpage)
  local panel = require("codediff.ui.lifecycle").get_panel(tabpage)
  if not panel or panel.name ~= "explorer" then return end

  local tree = panel.view.tree
  for _, group in ipairs(tree:get_nodes()) do
    for _, id in ipairs(group:get_child_ids() or {}) do
      local node = tree:get_node(id)
      local top_directory = (node.data.dir_path or ""):match("^[^/]+")
      if FOLDED_DIRECTORIES[top_directory] then node:collapse() end
    end
  end
  tree:render()
end

local function prepare_diff(event)
  require("diff-comment").map_keys(event.data.tabpage)
  fold_directories(event.data.tabpage)
end

-- The usual color of code comments is too dark on the green and red of a diff.
local function brighten_code_comments(event)
  local session = assert(require("codediff").get_session(event.data.tabpage))
  for _, pane in ipairs({ session.modified, session.original }) do
    if pane.winid then vim.api.nvim_win_set_hl_ns(pane.winid, DIFF_COLORS) end
  end
end

-- TODO: revisit after a plugin update, https://github.com/esmuellert/codediff.nvim/issues/50
-- codediff turns wrapping off, and Neovim remembers that for each file after the diff closes.
local function restore_wrapping()
  local is_file = vim.bo.buftype == ""
  if is_file and not is_in_diff() then vim.wo[0][0].wrap = vim.go.wrap end
end

-- TODO: use `position = "right"` once https://github.com/esmuellert/codediff.nvim/issues/430 is done.
-- Today the plugin sizes a list on the right as a bottom panel, so the position
-- stays "left" and only the side of the new window changes.
local function open_file_list_on_right()
  local Split = require("codediff.ui.lib.split")
  local create_split = Split.new
  ---@diagnostic disable-next-line: duplicate-set-field
  Split.new = function(split_opts)
    local split = create_split(split_opts)
    if split._position == "left" then split._position = "right" end
    return split
  end
end

return {
  "esmuellert/codediff.nvim",
  version = "*",
  cmd = "CodeDiff",
  keys = {
    { "<leader>gd", toggle_diff, desc = "[G]it [D]iff of changes" },
    -- herdr sends this key from any pane of the workspace, see ~/.config/herdr/switch-diff.sh.
    { "<D-g>", show_diff, mode = { "n", "i", "x" }, desc = "Show the diff of changes" },
    { "<leader>gb", "<cmd>CodeDiff origin/HEAD...<CR>", desc = "[G]it diff of [B]ranch" },
    { "<leader>gh", "<cmd>CodeDiff history<CR>", desc = "[G]it [H]istory" },
  },
  opts = {
    diff = { layout = "inline", cycle_hunks_across_files = true },
    explorer = { view_mode = "tree", auto_open_on_cursor = true },
    -- `i` and `S` belong to the comments, see lua/diff-comment.lua.
    keymaps = {
      view = {
        next_hunk = "n",
        prev_hunk = "N",
        next_file = "<Tab>",
        prev_file = "<S-Tab>",
      },
      explorer = { fold_open = "l", fold_close = "h", stage_all = "A", toggle_view_mode = false },
      history = { toggle_view_mode = false },
    },
  },
  config = function(_, opts)
    require("codediff").setup(opts)
    open_file_list_on_right()

    local group = vim.api.nvim_create_augroup("diff-view", { clear = true })
    vim.api.nvim_create_autocmd("User", { group = group, pattern = "CodeDiffOpen", callback = prepare_diff })
    vim.api.nvim_create_autocmd("User", { group = group, pattern = "CodeDiffRender", callback = brighten_code_comments })
    vim.api.nvim_create_autocmd("BufWinEnter", { group = group, callback = restore_wrapping })
  end,
}
