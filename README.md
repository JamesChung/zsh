# Zsh & macOS System Setup

Personal Zsh configuration, dotfiles, and macOS bootstrap scripts designed for fast startup and easy reproducibility.

## Quick Start

### Prerequisites
- macOS
- Git (pre-installed or via Xcode Command Line Tools)
- SSH key configured for GitHub

### Bootstrap a New Machine
```bash
git clone git@github.com:JamesChung/zsh.git ~/.zsh
~/.zsh/setup.sh
exec zsh
```

`setup.sh` will:
1. Install Homebrew (if missing) and install all formulae & casks from `Brewfile`.
2. Clone companion config repos (`ghostty-config`, `nvim-config`).
3. Symlink `.zshenv`, `.zprofile`, `.zshrc`, `.gitconfig`, and `starship.toml`.
4. Ensure `zsh` is your default shell.

## Repository Structure

```text
~/.zsh/
├── .zshenv             # Always sourced: ZDOTDIR, XDG vars, PATH dedup, Cargo
├── .zprofile           # Login shells: Homebrew, toolchains (Swift, mise shims, Go, SDKMAN), PATH, env vars
├── .zshrc              # Interactive shells: history, completions, aliases, functions, lazy/cached init
├── .gitconfig          # Global Git configuration (delta pager, nvim editor, zdiff3)
├── starship.toml       # Starship prompt configuration (symlinked to ~/.config/starship.toml)
├── Brewfile            # Exported Homebrew taps, formulae, and casks
├── setup.sh            # Fresh macOS bootstrap script
└── upgrade_everything.sh # System & toolchain upgrade script (`uge` alias)
```

## Shell Design & Performance

- **No plugin framework overhead**: Uses native Zsh options, completions, and Homebrew's `zsh-syntax-highlighting` directly.
- **Zero-fork warm startup**:
  - `compinit` rebuilds `.zcompdump` at most once every 24 hours via `zsh/stat`.
  - `starship`, `fzf`, and `zoxide` init scripts are cached under `~/.cache/zsh/` and automatically regenerate whenever their Homebrew binary upgrades.
  - Heavy CLIs (`sdk`, `kubectl`, `helm`) are lazy-loaded on first use, while SDKMAN candidate binaries (`java`, `quarkus`) are on `PATH` immediately.

## Common Maintenance

- **Upgrade everything (Homebrew, Brewfile, Rust, Swift, uv, mise, npm):**
  ```zsh
  uge
  ```
- **Sync `Brewfile` manually:**
  ```zsh
  brew bundle dump --force --file=~/.zsh/Brewfile
  ```
- **Clear cached shell init scripts** (rarely needed; auto-invalidated on upgrade):
  ```zsh
  rm -rf ~/.cache/zsh ~/.zsh/.zcompdump*
  ```
