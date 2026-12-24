# Plugins
# =========================================================

export ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
ZPLUGINDIR="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/plugins"
ZCOMPLETIONS="${ZPLUGINDIR:h}/completions"
mkdir -p "$ZPLUGINDIR" "$ZCOMPLETIONS" "$ZSH_CACHE_DIR/completions"
autoload -Uz is-at-least

_zplugin_load() {
  local plugin_path="${ZPLUGINDIR}/${2}"
  if [[ ! -d "$plugin_path" ]]; then
    echo "Installing ${2}..." >&2
    git clone --depth=1 "https://github.com/${1}/${2}" "$plugin_path" \
      || { echo "ERROR: failed to install ${2}" >&2; return 1; }
  fi
  if [[ -f "${plugin_path}/${2}.plugin.zsh" ]]; then
    source "${plugin_path}/${2}.plugin.zsh"
  else
    local -a found=("${plugin_path}"/*.plugin.zsh(N))
    (( $#found )) && source "$found[1]" \
      || { echo "ERROR: no .plugin.zsh in $plugin_path" >&2; return 1; }
  fi
}

zplugin-update() {
  local dir
  for dir in "$ZPLUGINDIR"/*(N/) "$OMZDIR"; do
    [[ -d "$dir/.git" ]] || continue
    echo "Updating ${dir:t}..."
    git -C "$dir" pull --ff-only --quiet || echo "FAILED: ${dir:t}" >&2
  done
}

# --- completions first: fpath, then compinit ---------------------
_zplugin_load zsh-users zsh-completions
fpath=("$ZCOMPLETIONS" "$ZSH_CACHE_DIR/completions" /usr/share/zsh/vendor-completions $fpath)
autoload -Uz compinit
compinit -d "$ZSH_CACHE_DIR/zcompdump"

# Completions Fedora doesn't ship. Generate into $ZSH_CACHE_DIR/completions
# (already on fpath), once per tool upgrade:
#   opencode --completions zsh        > "$ZSH_CACHE_DIR/completions/_opencode"
#   starship completions zsh          > "$ZSH_CACHE_DIR/completions/_starship"
#   warp-cli generate-completions zsh > "$ZSH_CACHE_DIR/completions/_warp-cli"
#   lazygit completion zsh            > "$ZSH_CACHE_DIR/completions/_lazygit"
#   herdr completion zsh              > "$ZSH_CACHE_DIR/completions/_herdr"
#   fnm completions --shell=zsh       > "$ZSH_CACHE_DIR/completions/_fnm"
# docker comes from /usr/share/zsh/vendor-completions/_docker (no generation).
# aws has no zsh file; bridge the AWS completer instead:
#   autoload -Uz bashcompinit && bashcompinit && complete -C aws_completer aws
# No completion available: lazydocker. Bun ships its own (_bun in local.zsh).

# --- plugins ------------------------------------------------------
_zplugin_load zsh-users zsh-autosuggestions
# _zplugin_load zsh-users zsh-history-substring-search

# --- completion UI, then highlighting last ------------------------
_zplugin_load Aloxaf fzf-tab
_zplugin_load zdharma-continuum fast-syntax-highlighting