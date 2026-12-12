# dotfiles: agent review environment

zsh + Oh My Zsh, Neovim (review-focused, no Nerd Font icons, touch-friendly),
herdr (terminal workspace for AI agents) and review tools. Works over SSH,
including from a phone with Termux.

## Install

```sh
git clone <this-repo> ~/dotfiles && ~/dotfiles/install.sh
```

Safe to re-run. Existing files are moved to `*.bak-<date>` before being replaced by links.

| Platform | What install.sh does |
|---|---|
| Linux / macOS | zsh, Oh My Zsh + plugins + catppuccin theme, Neovim ≥ 0.12, lazygit, glow, revdiff, herdr, herdr-gitview plugin, agent integrations, nvim plugins, config links |
| Termux (Android) | zsh, Oh My Zsh + plugins, nvim, openssh, mosh, Termux extra-keys. herdr does not run on Android: SSH into the PC (`ssh -t user@pc herdr`) |

Needs `sudo` only to install missing system packages (git, curl, zsh, fzf, ripgrep).
Machine-specific shell settings go in `~/.zshrc.local` (not in the repo).

## Layout

```
home/.zshrc                       -> ~/.zshrc
home/.config/nvim/                -> ~/.config/nvim   (LazyVim, no icons, catppuccin frappe)
home/.config/herdr/config.toml    -> ~/.config/herdr/config.toml
home/.config/herdr/plugins/config/chmarax.gitview/config.toml
home/.config/glow/glow.yml        -> ~/.config/glow/glow.yml
home/.config/lazygit/config.yml   -> ~/.config/lazygit/config.yml   (catppuccin frappe)
termux/.termux/termux.properties  -> ~/.termux/termux.properties   (Termux only)
```

## Keys

### herdr (prefix `Ctrl-b`)

| Key | Does |
|---|---|
| `prefix h/j/k/l` or `Ctrl-Alt h/j/k/l` | Move between panes |
| `prefix Tab` | Last pane |
| `prefix Alt-1..9` | Jump to agent N |
| `prefix g` then `b` / `d` | Agents that are blocked / done |
| `prefix z` | Zoom pane |
| `prefix d` / `prefix Alt-d` | gitview sidebar / own tab (diff, stage, notes to agents) |
| `prefix Alt-r` / `prefix Alt-f` | revdiff: review changes / browse all files |
| `prefix Alt-g` | lazygit popup |
| `prefix Alt-m` | glow: browse/read markdown |

### nvim (leader `Space`)

Stock [LazyVim](https://www.lazyvim.org/keymaps) keys (`Space` then wait for the menu), with plain text instead of Nerd Font icons. Extras:

| Key | Does |
|---|---|
| `jk` (quickly) | Leave insert mode, like Esc |
| `Space go` | Inline diff of git changes in the whole file |
| `Space gd` / `Space gs` | Jump to changed hunks / changed files |
| `]h` / `[h` | Next / previous change |
| `Space ac` / `al` / `as` / `aS` / `ai` | herdr agents: comment / list / paste / submit / insert reference |
| `Space cp` / `Space um` | Markdown preview in browser / toggle in-buffer render |
| `Ctrl-a` / `Ctrl-x` / `Ctrl-.` | opencode: ask / action / toggle |

### zsh

| Key | Does |
|---|---|
| `→` | Accept the grey suggestion |
| `Ctrl-R` | Fuzzy history search |
| `Ctrl-T` / `Alt-C` | Fuzzy file / folder |
| `lv` | Old LazyVim config (if `~/.config/nvim-lazyvim` exists) |

## Updating

- nvim plugins: `:Lazy update` in nvim, then commit `lazy-lock.json`
- Tool versions: edit the pinned versions at the top of `install.sh`
