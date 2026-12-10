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
home/.config/nvim/                -> ~/.config/nvim   (init.lua + nvim-pack-lock.json)
home/.config/herdr/config.toml    -> ~/.config/herdr/config.toml
home/.config/herdr/plugins/config/chmarax.gitview/config.toml
home/.config/glow/glow.yml        -> ~/.config/glow/glow.yml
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

| Key | Does |
|---|---|
| `Space e` / `Space E` | Folder tree / reveal current file |
| `Space d` / `Space D` / `Space l` | Diff: uncommitted / branch vs main / history |
| `]h` `[h`, `Space hs/hr/hp` | Hunks: next/prev, stage/reset/preview |
| `Space ff/fg/fb` | Find file / grep / buffers |
| `Space ac` / `al` / `as` / `aS` / `ai` | herdr agents: comment / list / paste / submit / insert reference |
| `Space m` | Markdown preview (glow) |

Touch: tap moves the cursor, swipe scrolls, double-tap opens in the tree and the diff file list.

### zsh

| Key | Does |
|---|---|
| `→` | Accept the grey suggestion |
| `Ctrl-R` | Fuzzy history search |
| `Ctrl-T` / `Alt-C` | Fuzzy file / folder |
| `lv` | Old LazyVim config (if `~/.config/nvim-lazyvim` exists) |

## Updating

- nvim plugins: `:lua vim.pack.update()` in nvim, then commit `nvim-pack-lock.json`
- Tool versions: edit the pinned versions at the top of `install.sh`
