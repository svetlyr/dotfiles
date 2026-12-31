#!/bin/sh
# Switches between the coding agent and the diff view of the Neovim in another tab of the same workspace.
# Starts Neovim in a new tab when the workspace has none.
herdr=${HERDR_BIN_PATH:-herdr}

workspace_panes() {
  "$herdr" pane list | jq -r --arg workspace "$HERDR_ACTIVE_WORKSPACE_ID" \
    ".result.panes[] | select(.workspace_id == \$workspace) | $1"
}

is_nvim() {
  "$herdr" pane process-info --pane "$1" |
    jq -e 'any(.result.process_info.foreground_processes[]; .name == "nvim")' >/dev/null
}

if is_nvim "$HERDR_ACTIVE_PANE_ID"; then
  agent_tab=$(workspace_panes 'select(.agent) | .tab_id' | head -n 1)
  [ -n "$agent_tab" ] && "$herdr" tab focus "$agent_tab"
  exit
fi

for entry in $(workspace_panes 'select(.agent == null) | .pane_id + "=" + .tab_id'); do
  pane=${entry%=*}
  is_nvim "$pane" || continue
  "$herdr" tab focus "${entry#*=}"
  "$herdr" pane send-keys "$pane" cmd+g
  exit
done

pane=$("$herdr" tab create --workspace "$HERDR_ACTIVE_WORKSPACE_ID" --cwd "$HERDR_ACTIVE_PANE_CWD" --label nvim --focus |
  jq -r .result.root_pane.pane_id)
"$herdr" pane run "$pane" "nvim +CodeDiff"
