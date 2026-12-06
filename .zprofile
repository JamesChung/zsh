# ~/.zsh/.zprofile — sourced once by login shells (PATH & environment)

# ── Package Managers & Toolchains ──────────────────────────────────────────────

# Homebrew (Apple Silicon first, Intel fallback)
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Swiftly (Swift toolchain manager)
[[ -f "$HOME/.swiftly/env.sh" ]] && source "$HOME/.swiftly/env.sh"

# mise (expose shims for non-interactive login shells/IDEs; interactive shells use `mise activate` in .zshrc)
if (( $+commands[mise] )) && [[ ! -o interactive ]]; then
  _mise_shims="${XDG_DATA_HOME:-$HOME/.local/share}/mise/shims"
  [[ -d "$_mise_shims" ]] && path=("$_mise_shims" $path)
  unset _mise_shims
fi

# Go (avoid spawning `go env` on every login)
if (( $+commands[go] )); then
  export GOPATH="${GOPATH:-$HOME/go}"
  [[ -d "$GOPATH/bin" ]] && path+=("$GOPATH/bin")
fi

# SDKMAN (expose current candidates immediately; `sdk` CLI is lazy-loaded in .zshrc)
export SDKMAN_DIR="$HOME/.sdkman"
if [[ -d "$SDKMAN_DIR/candidates" ]]; then
  for _sdk_current in "$SDKMAN_DIR"/candidates/*/current(N); do
    _sdk_name="${_sdk_current:h:t:u}"
    export "${_sdk_name}_HOME=$_sdk_current"
    [[ -d "$_sdk_current/bin" ]] && path=("$_sdk_current/bin" $path)
  done
  unset _sdk_current _sdk_name
fi

# ── User & Application Binaries ────────────────────────────────────────────────

[[ -d "$HOME/.antigravity-ide/antigravity-ide/bin" ]] && path=("$HOME/.antigravity-ide/antigravity-ide/bin" $path)
[[ -d "$HOME/.local/bin" ]]                           && path=("$HOME/.local/bin" $path)
[[ -d "$HOME/Library/Application Support/Coursier/bin" ]] && path+=("$HOME/Library/Application Support/Coursier/bin")

# ── Environment Variables ──────────────────────────────────────────────────────

export EDITOR="nvim"
export VISUAL="nvim"

export ICLOUD="$HOME/Library/Mobile Documents/com~apple~CloudDocs"
export IBOOKS="$HOME/Library/Mobile Documents/iCloud~com~apple~iBooks/Documents"

export CHROME_EXECUTABLE="/Applications/Brave Browser.app/Contents/MacOS/Brave Browser"
export USE_GKE_GCLOUD_AUTH_PLUGIN="True"
