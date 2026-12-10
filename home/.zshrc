# Shared zsh config (dotfiles repo). Machine-specific lines go in ~/.zshrc.local.

export ZSH="$HOME/.oh-my-zsh"

# Prompt: catppuccin theme (github.com/JannoTjarks/catppuccin-zsh), linked by install.sh
ZSH_THEME="catppuccin"
CATPPUCCIN_FLAVOR="frappe"        # mocha | frappe | macchiato | latte
CATPPUCCIN_SHOW_TIME=true
CATPPUCCIN_SHOW_HOSTNAME="ssh"    # never | always | ssh  (shows host when connected from the phone)

# fzf: Ctrl-R fuzzy history, Ctrl-T files, Alt-C folders
# zsh-autosuggestions: grey suggestion from history, accept with Right arrow
# zsh-syntax-highlighting: must stay last
plugins=(git fzf zsh-autosuggestions zsh-syntax-highlighting)

source "$ZSH/oh-my-zsh.sh"

# History (Oh My Zsh already shares history between shells and skips duplicates)
HISTSIZE=50000
SAVEHIST=50000

# Editor: nvim (herdr scrollback, gitview, git, revdiff)
export EDITOR=nvim
export VISUAL=nvim

# Old LazyVim config, if present: run with `lv`
[ -d "$HOME/.config/nvim-lazyvim" ] && alias lv='NVIM_APPNAME=nvim-lazyvim nvim'

# Machine-specific settings (not in the repo)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# Tools installed by install.sh live here; keep it first in PATH
export PATH="$HOME/.local/bin:$PATH"
