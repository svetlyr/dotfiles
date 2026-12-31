# AGENTS.md

Personal Neovim configuration in Lua. It runs in two hosts: terminal Neovim and VS Code through vscode-neovim. The host is detected with `vim.g.vscode`. It needs Neovim 0.13 and uses lazy.nvim.

## Structure

```
init.lua                  # Startup order: options, autocmds, colorscheme, keymaps, plugins
lua/
├── options.lua           # Options, split by host
├── autocmds.lua          # Global autocmds, split by host
├── keymaps.lua           # Global keymaps, split by host
├── lazy-bootstrap.lua    # Clones lazy.nvim on first run
├── lazy-init.lua         # Chooses which plugin specs load in each host
├── plugins.lua           # Plugins for both hosts
├── config-native/        # Plugins for terminal Neovim, one spec per file
├── config-vscode/        # Plugins for VS Code, plus copies of its settings, keybindings and extension list
├── prettify-ts/          # TypeScript hover with the expanded type
├── diff-comment.lua      # Comment keys of the diff view, used by config-native/diff-view.lua
├── herdr-agent.lua       # Writes into the prompt of the coding agent in the same herdr tab
└── horizon/              # Vendored colorscheme with local changes
colors/horizon.lua        # Entry for `:colorscheme horizon`
after/queries/ecma/       # Treesitter highlights for JavaScript and TypeScript, matching VS Code
```

## Keyboard layout

The user types on "Better Programmer Dvorak", a macOS layout. Each row below lists the keys from left to right, starting at the key left of `1` on a US keyboard.

```text
          without Shift                with Shift
number    $ + [ { ( & = ) } ] * ! |    ~ 1 2 3 4 5 6 7 8 9 0 % `
top       ; , . p y f g c r l / @ \    : < > P Y F G C R L ? ^ #
home      a o e u i d h t n s -        A O E U I D H T N S _
bottom    ' q j k x b m w v z          " Q J K X B M W V Z
```

- Digits need Shift, in the usual order from 1 to 0. Brackets and braces do not need Shift.
- `[` and `]` are far apart, on the US keys `2` and `9`, so pairs such as `[c` and `]c` are awkward.
- `h` is on the home row, `l` is above it, `j` and `k` are below it on the left.
- Suggest new keys for this layout, not for QWERTY.

## Rules

- Keep the hosts separate: terminal plugins go in `lua/config-native/`, VS Code plugins in `lua/config-vscode/`, shared ones in `lua/plugins.lua`.
- Every Lua file in `lua/config-native/` and `lua/config-vscode/` returns a lazy.nvim spec. Put other modules directly in `lua/`.
- `lua/horizon/` is vendored: change it only for colorscheme work.
- The repository is public. Before committing `lua/config-vscode/settings.json`, remove company addresses that came from the live VS Code settings.
- Format with StyLua (`.stylua.toml`). Name module constants in `SCREAMING_SNAKE_CASE`, everything else in `snake_case`.
- Write a comment only for a reason the code cannot show.
- Run git commands that change state one at a time, never chained with `&&`.
- After an edit, check that `nvim --headless "+qa"` prints nothing.
