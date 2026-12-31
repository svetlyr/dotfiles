# Neovim config

My personal Neovim setup. One config serves two hosts:

- **Terminal Neovim**, with LSP, completion, fuzzy finder, file tree, formatting and git review.
- **VS Code** through [vscode-neovim](https://github.com/vscode-neovim/vscode-neovim), where VS Code draws the UI and Neovim handles the editing motions.

## Requirements

- Neovim 0.13
- `git`, `make` and a C compiler
- [`tree-sitter`](https://github.com/tree-sitter/tree-sitter) CLI, for the syntax parsers
- [`ripgrep`](https://github.com/BurntSushi/ripgrep), for text search
- A [Nerd Font](https://www.nerdfonts.com/), for icons

Install these with `:Mason` (nothing installs them automatically): `lua-language-server`, `stylua`, `markdownlint`.

TypeScript support needs `typescript-language-server` on the `PATH` and TypeScript 6 or older installed in the project itself.

## Installation

```sh
git clone https://github.com/svetlyr/vscode-neovim-config.git ~/.config/nvim
nvim
```

The first start installs [lazy.nvim](https://github.com/folke/lazy.nvim) and all plugins. The leader key is space. Press it and wait to see the available keys.

For VS Code, install the extensions from `lua/config-vscode/extensions.txt` and copy `settings.json` and `keybindings.json` from the same folder. Change the `vscode-neovim.neovim*Paths` settings to the paths on your machine.

## File structure

```
├── init.lua
├── lua
│   ├── options.lua
│   ├── autocmds.lua
│   ├── keymaps.lua
│   ├── lazy-bootstrap.lua      --- installs lazy.nvim
│   ├── lazy-init.lua           --- chooses the plugins for each host
│   ├── plugins.lua             --- shared plugins
│   ├── config-native           --- terminal Neovim plugins
│   ├── config-vscode           --- VS Code plugins, settings, keybindings and extensions
│   ├── prettify-ts             --- TypeScript hover with the expanded type
│   ├── diff-comment.lua        --- comments on a diff
│   ├── herdr-agent.lua         --- writes into the prompt of a coding agent in herdr
│   └── horizon                 --- colorscheme, based on LunarVim's horizon.nvim
├── colors
│   └── horizon.lua
└── after/queries/ecma          --- JavaScript and TypeScript highlights
```

## Git diff

| Key | Action |
| --- | --- |
| `<leader>gd` | Uncommitted changes, press again to switch between diff and code |
| `<leader>gb` | Current branch against the default branch |
| `<leader>gh` | History |

Inside a diff, `i` asks for a comment and adds it to the prompt of the coding agent. `<Tab>` in the comment box switches between note, suggestion, issue and praise. `S` sends that prompt and `g?` shows every key. Comments need [herdr](https://herdr.dev) with a coding agent in the same workspace.

## VSCode lazydev.nvim like functionality
You can achieve the same functionality provided by [lazydev.nvim](https://github.com/folke/lazydev.nvim) by installing [Lua LSP](https://marketplace.visualstudio.com/items?itemName=sumneko.lua) for VSCode and adding your neovim plugins install directory to the workspace. (varies by package manager)

  ```json
  "Lua.diagnostics.libraryFiles": "Enable",
  "Lua.workspace.library": [
    "$HOME/.local/share/nvim/lazy/"
  ],
  ```
