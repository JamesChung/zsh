# ~/.zsh/.zshrc — sourced by interactive Zsh shells

# ── Shell Options & History ────────────────────────────────────────────────────

setopt auto_cd              # Type a directory name to cd into it
setopt interactive_comments # Allow # comments in interactive commands
setopt rmstarsilent         # Do not prompt for confirmation on `rm *`

HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

setopt extended_history       # Record command timestamps and durations
setopt hist_expire_dups_first # Drop duplicates first when trimming history
setopt hist_ignore_dups       # Skip consecutive duplicate commands
setopt hist_ignore_space      # Skip commands prefixed with a leading space
setopt hist_verify            # Preview history expansions before executing
setopt share_history          # Share history across concurrent sessions

# ── Keybindings ────────────────────────────────────────────────────────────────

bindkey -e # Emacs-style line editing

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search

bindkey '^[[A'  up-line-or-beginning-search   # Up arrow: prefix history search
bindkey '^[[B'  down-line-or-beginning-search # Down arrow: prefix history search
bindkey '^[[3~' delete-char                   # Forward Delete
bindkey '^[[H'  beginning-of-line             # Home
bindkey '^[[F'  end-of-line                   # End

# ── Completions ────────────────────────────────────────────────────────────────

if [[ -n "${HOMEBREW_PREFIX:-}" && -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]]; then
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
fi

# Rebuild .zcompdump at most once every 24 hours (zero-fork mtime check)
zmodload -F zsh/stat b:zstat
zmodload zsh/datetime
autoload -Uz compinit

_zcompdump="${ZDOTDIR:-$HOME}/.zcompdump"
if [[ -f "$_zcompdump" ]] && zstat -A _zcomp_mtime +mtime "$_zcompdump" \
  && (( EPOCHSECONDS - _zcomp_mtime[1] < 86400 )); then
  compinit -C -d "$_zcompdump"
else
  compinit -d "$_zcompdump"
fi
unset _zcompdump _zcomp_mtime

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'

# Lazy-load slow CLI completions on first invocation
_lazy_completion() {
  local cmd="$1" comp_cmd="$2" post_cmd="${3:-}"
  (( $+commands[$cmd] )) || return 0
  eval "${cmd}() {
    unfunction ${cmd}
    source <(${comp_cmd})
    ${post_cmd}
    ${cmd} \"\$@\"
  }"
}

_lazy_completion kubectl "command kubectl completion zsh"
_lazy_completion helm    "command helm completion zsh"
unfunction _lazy_completion

# ── Aliases ────────────────────────────────────────────────────────────────────

# File listing (eza with standard ls fallback)
if (( $+commands[eza] )); then
  alias ls="eza --icons -F"
  alias l.="eza -d .*"
  alias ll="eza -l --icons"
  alias la="eza -la --icons"
  alias lt="eza --tree --icons"
  alias llt="eza -l --tree --icons"      # Long list with tree
  alias lls="eza -l --sort=size --icons" # Sort by size
  alias lld="eza -lD --icons"            # Directories only
  alias lll="eza -l --icons -H"          # Include hard-link count
else
  alias ls="ls -F --color=auto"
  alias l.="ls -d .*"
  alias ll="ls -l"
fi

# Suffix aliases (type a filename directly to open it)
(( $+commands[bat] )) && alias -s md="bat"
if [[ -n "${EDITOR:-}" ]]; then
  alias -s {go,java,js,ts}="$EDITOR"
fi

# System upgrade shortcut
alias uge="zsh $ZDOTDIR/upgrade_everything.sh"

# ── Functions ──────────────────────────────────────────────────────────────────

# List directory contents automatically after changing directories
chpwd() {
  ls
}

npm-clear() {
  if [[ -d "$HOME/.npm/_logs" ]]; then
    rm -rf "$HOME/.npm/_logs"
    print "> Deleted npm logs."
  else
    print "> No npm logs."
  fi
}

npx-clear() {
  if [[ -d "$HOME/.npm/_npx" ]]; then
    rm -rf "$HOME/.npm/_npx"
    print "> Deleted npx cache."
  else
    print "> No npx cache."
  fi
}

kind-create() {
  if (( $+commands[kind] )); then
    kind create cluster --config "${ICLOUD}/Dev/kind-multi-node.yaml"
  else
    print "> kind is not installed."
  fi
}

kind-delete() {
  if (( $+commands[kind] )); then
    kind delete cluster
  else
    print "> kind is not installed."
  fi
}

# ── Tool Initialization ────────────────────────────────────────────────────────

# Cache static tool init scripts (auto-invalidates on binary upgrade, mtime change, or flag edits)
_cached_eval() {
  local name="$1" bin="$commands[$1]"
  shift
  [[ -n "$bin" ]] || return 0

  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
  local cache="$cache_dir/${name}.zsh"
  local stamp="${cache}.stamp"
  local key="${bin:A} | $*"

  if [[ ! -s "$cache" || ! -r "$stamp" || "$bin" -nt "$cache" || "$(< "$stamp")" != "$key" ]]; then
    local tmp_cache="${cache}.$$.tmp" tmp_stamp="${stamp}.$$.tmp"
    mkdir -p "$cache_dir"
    if "$@" >| "$tmp_cache" && [[ -s "$tmp_cache" ]]; then
      print -r -- "$key" >| "$tmp_stamp"
      command mv -f "$tmp_cache" "$cache"
      command mv -f "$tmp_stamp" "$stamp"
    else
      command rm -f "$tmp_cache" "$tmp_stamp"
      return 1
    fi
  fi

  [[ -s "$cache" ]] && source "$cache"
}

_cached_eval starship starship init zsh
_cached_eval fzf      fzf --zsh
_cached_eval zoxide   zoxide init --cmd cd zsh
unfunction _cached_eval

# Activate mise (not cached because activation snapshots live PATH / __MISE_ORIG_PATH)
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# Lazy-load SDKMAN CLI (candidate binaries are already on PATH via .zprofile)
if [[ -s "${SDKMAN_DIR:-$HOME/.sdkman}/bin/sdkman-init.sh" ]]; then
  sdk() {
    unfunction sdk
    source "${SDKMAN_DIR:-$HOME/.sdkman}/bin/sdkman-init.sh"
    sdk "$@"
  }
fi

# ── Syntax Highlighting (must be sourced last) ─────────────────────────────────

if [[ -n "${HOMEBREW_PREFIX:-}" && -f "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
