#!/usr/bin/env bash
# Set up the agent-review environment: zsh + Oh My Zsh, nvim, herdr, review tools.
# Safe to re-run. Existing files are moved to *.bak-<date> before linking.
#
#   ./install.sh            full setup (Linux / macOS)
#   On Termux (Android)     zsh + nvim + Termux keys only (herdr runs on the PC; you SSH in)
set -euo pipefail

DOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
STAMP="$(date +%Y%m%d-%H%M%S)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$BIN"
export PATH="$BIN:$PATH"

# Pinned versions (bump here)
NVIM_VERSION="0.12.4"
LAZYGIT_VERSION="0.61.1"
REVDIFF_VERSION="1.15.0"
GLOW_VERSION="3.1.0"

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# ---------------------------------------------------------------- platform
OS="$(uname -s)"; ARCH="$(uname -m)"
TERMUX=0; [ -n "${TERMUX_VERSION:-}" ] || [ -d /data/data/com.termux ] && TERMUX=1
case "$ARCH" in x86_64|amd64) ARCH=x86_64 ;; aarch64|arm64) ARCH=arm64 ;; *) warn "untested arch $ARCH" ;; esac

pkg_install() { # commands to check for -> installs the packages that provide missing ones
  local missing=() pkgs=() p
  for p in "$@"; do have "$p" || missing+=("$p"); done
  [ ${#missing[@]} -eq 0 ] && return
  # package names differ from command names in a few cases
  for p in "${missing[@]}"; do
    case "$p" in
      rg) pkgs+=(ripgrep) ;; nvim) pkgs+=(neovim) ;; ssh) pkgs+=(openssh) ;;
      *) pkgs+=("$p") ;;
    esac
  done
  log "installing packages: ${pkgs[*]}"
  if [ $TERMUX = 1 ]; then pkg install -y "${pkgs[@]}"
  elif [ "$OS" = Darwin ]; then brew install "${pkgs[@]}"
  elif have apt-get; then sudo apt-get update -qq && sudo apt-get install -y "${pkgs[@]}"
  elif have dnf; then sudo dnf install -y "${pkgs[@]}"
  elif have pacman; then sudo pacman -S --needed --noconfirm "${pkgs[@]}"
  else warn "install manually: ${pkgs[*]}"; fi
}

fetch_verify() { # url  sums_url  file -> downloads into $TMP and checks sha256
  local url="$1" sums="$2" file="$3"
  curl -fsSL -o "$TMP/$file" "$url"
  curl -fsSL -o "$TMP/$file.sums" "$sums"
  (cd "$TMP" && grep " $file\$" "$file.sums" | sha256sum -c - >/dev/null) \
    || { warn "checksum failed for $file"; return 1; }
}

install_tar_bin() { # name url sums file
  local name="$1"
  fetch_verify "$2" "$3" "$4"
  mkdir -p "$TMP/$name" && tar -xzf "$TMP/$4" -C "$TMP/$name"
  install -m 755 "$(find "$TMP/$name" -type f -name "$name" | head -1)" "$BIN/$name"
  log "$name -> $BIN/$name"
}

version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

# ---------------------------------------------------------------- 1. base packages + zsh
log "base packages"
if [ $TERMUX = 1 ]; then
  pkg_install git curl zsh fzf rg ssh mosh nvim
else
  pkg_install git curl zsh fzf rg
fi

# ---------------------------------------------------------------- 2. Oh My Zsh + plugins + theme
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  log "installing Oh My Zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
clone() { # url dir: clone, or update if already there
  if [ -d "$2/.git" ]; then git -C "$2" pull -q --ff-only || warn "could not update $2"
  else git clone -q --depth 1 "$1" "$2"; fi
}
log "zsh plugins + catppuccin theme"
clone https://github.com/zsh-users/zsh-autosuggestions     "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
clone https://github.com/JannoTjarks/catppuccin-zsh        "$HOME/.local/share/catppuccin-zsh"
mkdir -p "$ZSH_CUSTOM/themes"
ln -sfn "$HOME/.local/share/catppuccin-zsh/catppuccin.zsh-theme" "$ZSH_CUSTOM/themes/catppuccin.zsh-theme"
ln -sfn "$HOME/.local/share/catppuccin-zsh/catppuccin-flavors"   "$ZSH_CUSTOM/themes/catppuccin-flavors"

# ---------------------------------------------------------------- 3. tools
if [ $TERMUX = 0 ]; then
  # Neovim >= 0.12 (needed for the built-in plugin manager)
  cur="$(nvim --version 2>/dev/null | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' || echo 0)"
  if ! version_ge "$cur" "0.12.0"; then
    log "installing Neovim $NVIM_VERSION into ~/.local/nvim (found: $cur)"
    o=linux; [ "$OS" = Darwin ] && o=macos
    curl -fsSL -o "$TMP/nvim.tgz" \
      "https://github.com/neovim/neovim/releases/download/v$NVIM_VERSION/nvim-$o-$ARCH.tar.gz"
    rm -rf "$HOME/.local/nvim" && mkdir -p "$HOME/.local/nvim"
    tar -xzf "$TMP/nvim.tgz" -C "$HOME/.local/nvim" --strip-components=1
    ln -sfn "$HOME/.local/nvim/bin/nvim" "$BIN/nvim"
  fi

  if [ "$OS" = Darwin ]; then
    for t in lazygit glow revdiff; do have $t || brew install $t; done
  else
    gh_arch=$ARCH; [ $ARCH = x86_64 ] && rd_arch=amd64 || rd_arch=arm64
    have lazygit || install_tar_bin lazygit \
      "https://github.com/jesseduffield/lazygit/releases/download/v$LAZYGIT_VERSION/lazygit_${LAZYGIT_VERSION}_linux_$gh_arch.tar.gz" \
      "https://github.com/jesseduffield/lazygit/releases/download/v$LAZYGIT_VERSION/checksums.txt" \
      "lazygit_${LAZYGIT_VERSION}_linux_$gh_arch.tar.gz"
    have glow || install_tar_bin glow \
      "https://github.com/charmbracelet/glow/releases/download/v$GLOW_VERSION/glow_${GLOW_VERSION}_Linux_$gh_arch.tar.gz" \
      "https://github.com/charmbracelet/glow/releases/download/v$GLOW_VERSION/checksums.txt" \
      "glow_${GLOW_VERSION}_Linux_$gh_arch.tar.gz"
    have revdiff || install_tar_bin revdiff \
      "https://github.com/umputun/revdiff/releases/download/v$REVDIFF_VERSION/revdiff_${REVDIFF_VERSION}_linux_$rd_arch.tar.gz" \
      "https://github.com/umputun/revdiff/releases/download/v$REVDIFF_VERSION/revdiff_${REVDIFF_VERSION}_checksums.txt" \
      "revdiff_${REVDIFF_VERSION}_linux_$rd_arch.tar.gz"
  fi

  if ! have herdr; then
    log "installing herdr (official installer)"
    curl -fsSL https://herdr.dev/install.sh | sh
  fi
fi

# ---------------------------------------------------------------- 4. link configs
link() { # repo-relative-src  target
  local src="$DOT/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    mv "$dst" "$dst.bak-$STAMP"; warn "backed up $dst -> $dst.bak-$STAMP"
  fi
  ln -s "$src" "$dst"; log "linked $dst"
}
link home/.zshrc            "$HOME/.zshrc"
link home/.config/nvim      "$HOME/.config/nvim"
link home/.config/glow/glow.yml "$HOME/.config/glow/glow.yml"
# lazygit reads ~/Library/Application Support/lazygit on macOS: ask it where
LAZYGIT_DIR="$( (have lazygit && lazygit --print-config-dir) 2>/dev/null || echo "$HOME/.config/lazygit")"
link home/.config/lazygit/config.yml "$LAZYGIT_DIR/config.yml"
if [ $TERMUX = 1 ]; then
  link termux/.termux/termux.properties "$HOME/.termux/termux.properties"
  have termux-reload-settings && termux-reload-settings || true
else
  link home/.config/herdr/config.toml "$HOME/.config/herdr/config.toml"
  link home/.config/herdr/plugins/config/chmarax.gitview/config.toml \
       "$HOME/.config/herdr/plugins/config/chmarax.gitview/config.toml"
fi

# ---------------------------------------------------------------- 5. herdr plugins + integrations
if [ $TERMUX = 0 ] && have herdr; then
  log "herdr: gitview plugin + agent integrations"
  herdr plugin list 2>/dev/null | grep -q chmarax.gitview \
    || herdr plugin install ChmaraX/herdr-gitview --yes || warn "gitview install failed (is the herdr server running? start 'herdr' once and re-run)"
  for a in claude opencode codex; do
    have "$a" && { herdr integration install "$a" >/dev/null && log "herdr integration: $a"; } || true
  done
  herdr server reload-config >/dev/null 2>&1 || true
fi

# ---------------------------------------------------------------- 6. nvim plugins
if have nvim; then
  log "nvim: installing LazyVim plugins (pinned by lazy-lock.json)"
  nvim --headless '+Lazy! restore' +qa >/dev/null 2>&1 || warn "nvim first start reported an error; open nvim to see it"
fi

# ---------------------------------------------------------------- done
echo
log "done."
[ "$(basename "${SHELL:-}")" = zsh ] || warn "your login shell is ${SHELL:-unknown}; switch with:  chsh -s \"\$(command -v zsh)\""
[ -f "$HOME/.zshrc.local" ] || echo "   Put machine-specific shell settings in ~/.zshrc.local"
echo "   Open a new shell (or: exec zsh) to load everything."
if [ $TERMUX = 1 ]; then
  echo "   herdr was skipped: it does not support Android. Use it on your PC over SSH:  ssh -t user@pc herdr"
fi
