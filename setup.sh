#!/usr/bin/env bash
# ~/.zsh/setup.sh — bootstrap a fresh macOS development environment

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m'

info()    { printf "%b[INFO]%b %s\n" "${BLUE}" "${NC}" "$1"; }
success() { printf "%b[OK]%b   %s\n" "${GREEN}" "${NC}" "$1"; }
error()   { printf "%b[ERR]%b  %s\n" "${RED}" "${NC}" "$1" >&2; }

link_file() {
  local src="$1"
  local dst="$2"

  if [[ ! -f "$src" ]]; then
    info "Source not found ($src), skipping"
    return 0
  fi

  mkdir -p "$(dirname "$dst")"

  if [[ -L "$dst" ]]; then
    info "$dst symlink already exists, skipping"
  elif [[ -e "$dst" ]]; then
    info "Backing up existing $dst -> ${dst}.backup"
    mv "$dst" "${dst}.backup"
    ln -s "$src" "$dst"
    success "Linked $dst -> $src"
  else
    ln -s "$src" "$dst"
    success "Linked $dst -> $src"
  fi
}

clone_repo() {
  local repo="$1"
  local dest="$2"
  local label="$3"

  if [[ -d "$dest" ]]; then
    info "$label already exists ($dest), skipping"
  else
    info "Cloning $label..."
    git clone "$repo" "$dest"
    success "Cloned $label"
  fi
}

main() {
  printf "=========================================\n"
  printf "Starting macOS environment setup...\n"
  printf "=========================================\n"

  # 1. Homebrew
  if ! command -v brew >/dev/null 2>&1; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
    success "Homebrew installed"
  else
    success "Homebrew already installed"
  fi

  info "Updating Homebrew..."
  brew update

  if [[ -f "$SCRIPT_DIR/Brewfile" ]]; then
    info "Installing packages from Brewfile..."
    brew bundle install --file="$SCRIPT_DIR/Brewfile"
    success "Brewfile packages installed"
  else
    error "Brewfile not found in $SCRIPT_DIR"
    exit 1
  fi

  # 2. Configuration repositories
  mkdir -p "$HOME/.config"
  clone_repo "git@github.com:JamesChung/ghostty-config.git" "$HOME/.config/ghostty" "Ghostty config"
  clone_repo "git@github.com:JamesChung/nvim-config.git"    "$HOME/.config/nvim"    "Neovim config"
  clone_repo "git@github.com:JamesChung/zsh.git"            "$HOME/.zsh"            "Zsh config"

  # 3. Symlinks
  info "Linking dotfiles..."
  link_file "$HOME/.zsh/.zshenv"       "$HOME/.zshenv"
  link_file "$HOME/.zsh/.zprofile"     "$HOME/.zprofile"
  link_file "$HOME/.zsh/.zshrc"        "$HOME/.zshrc"
  link_file "$HOME/.zsh/.gitconfig"    "$HOME/.gitconfig"
  link_file "$HOME/.zsh/starship.toml" "$HOME/.config/starship.toml"

  # 4. Default shell
  local zsh_path
  zsh_path="$(command -v zsh)"
  if [[ "${SHELL:-}" != "$zsh_path" ]]; then
    info "Setting default shell to $zsh_path..."
    chsh -s "$zsh_path"
    success "Default shell set to $zsh_path"
  else
    success "Default shell is already $zsh_path"
  fi

  printf "\n=========================================\n"
  success "Setup complete! Run: exec zsh"
  printf "=========================================\n"
}

main "$@"
