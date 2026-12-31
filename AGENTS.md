# AGENTS.md

> Structural map for AI agents and new contributors. Update when the project layout changes.

## Project Overview

Personal dotfiles for a Fedora Linux workstation and a macOS laptop: shell profiles, Ghostty, herdr, Neovim and VS Code configuration. Plain config files, no install script or build step. See `.ai-factory/DESCRIPTION.md` for details.

## Tech Stack

- **Shell:** bash (Fedora), zsh (macOS)
- **Terminal:** Ghostty, herdr
- **Editors:** Neovim, VS Code with vscode-neovim
- **Target OS:** Fedora Linux with Wayland, macOS
- **Framework / Database / ORM:** none

## Project Structure

```
.
├── .bashrc            # bash profile (Fedora): PATH, prompt, tool init, aliases
├── .zprofile          # zsh login profile (macOS): PATH and Homebrew setup that .zshrc relies on
├── .zshrc             # zsh profile (macOS): completion, prompt, tool init, aliases
├── ghostty/
│   └── config         # Ghostty terminal settings
├── herdr/
│   ├── config.toml    # herdr theme and keys
│   └── switch-diff.sh # Switches between the coding agent and the Neovim diff view
├── nvim/              # Neovim config, copied from the vscode-neovim-config repository
│   └── lua/config-vscode/  # VS Code settings, keybindings and extensions list
├── claude/            # Claude Code user config: instructions, settings, hooks, skills, status line
├── .ai-factory/       # AI Factory context (description, rules, architecture, config)
└── .claude/           # Claude Code skills and agents
```

## Key Entry Points

| File | Purpose |
|------|---------|
| `.bashrc` | Shell profile, deployed to `~/.bashrc` |
| `.zprofile` | Login shell profile, deployed to `~/.zprofile` |
| `.zshrc` | Shell profile, deployed to `~/.zshrc` |
| `ghostty/config` | Terminal config, deployed to `~/.config/ghostty/config` |
| `herdr/config.toml` | herdr config, deployed to `~/.config/herdr/config.toml` |
| `nvim/init.lua` | Neovim entry point, `nvim/` deployed to `~/.config/nvim/` |
| `claude/settings.json` | Claude Code settings, `claude/` deployed to `~/.claude/` |

## Documentation

No README or docs directory yet. `/aif-docs` maintains this section.

## AI Context Files

| File | Purpose |
|------|---------|
| AGENTS.md | This structural map |
| .ai-factory/DESCRIPTION.md | Project description and detected stack |
| .ai-factory/ARCHITECTURE.md | Architecture guidelines |
| .ai-factory/rules/base.md | Detected coding conventions |
| .ai-factory/config.yaml | AI Factory settings (languages, paths, git) |

## Agent Rules

- Run shell commands one at a time instead of chaining them with `&&`.
  - Incorrect: `git checkout master && git pull`
  - Correct: first `git checkout master`, then `git pull origin master`
- Never commit without an explicit request.
- Shell profile changes must not break login: keep existence guards around optional tooling.
