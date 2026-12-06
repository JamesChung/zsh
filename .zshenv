# ~/.zsh/.zshenv — sourced by all Zsh invocations (keep minimal and fork-free)

# Store Zsh dotfiles, history, and compdumps in ~/.zsh
export ZDOTDIR="$HOME/.zsh"

# XDG Base Directory defaults
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# Automatically deduplicate PATH and FPATH entries
typeset -U path PATH fpath FPATH

# Rust / Cargo
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"
