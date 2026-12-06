#!/bin/zsh
# ~/.zsh/upgrade_everything.sh — update Homebrew, Brewfile, and language toolchains

set -uo pipefail

step() {
  print -P "\n%F{blue}==>%f %B$1%b"
}

main() {
  if (( $+commands[brew] )); then
    step "Upgrading Homebrew formulae & casks"
    brew update
    brew upgrade --yes
    brew upgrade --cask --yes
    brew autoremove
    brew cleanup --prune=all

    step "Syncing Brewfile"
    brew bundle dump --force --file="${ZDOTDIR:-$HOME/.zsh}/Brewfile"
  fi

  if (( $+commands[rustup] )); then
    step "Upgrading Rust toolchains"
    rustup update
  fi

  if (( $+commands[swiftly] )); then
    step "Upgrading Swift toolchains"
    swiftly update
  fi

  if (( $+commands[uv] )); then
    step "Upgrading uv tools"
    uv tool upgrade --all
  fi

  if (( $+commands[mise] )); then
    step "Upgrading mise tools (Node LTS)"
    mise use --global node@lts
    mise upgrade --global
    eval "$(mise activate zsh --shims)"
  fi

  if (( $+commands[npm] )); then
    step "Upgrading global npm packages"
    npm outdated -g || true
    npm update -g
  fi

  print -P "\n%F{green}✓%f %BAll upgrades complete.%b"
}

main "$@"
