# If 'fresh' is installed
if command -v fresh >/dev/null 2>&1; then
  export EDITOR=fresh
else
  export EDITOR=nano
fi

# Set VISUAL to be the same as EDITOR
export VISUAL="$EDITOR"

export TERM=xterm-256color

# Load the built-in completion system.
autoload -Uz compinit
compinit -d ~/.cache/zcompdump

#############################################

# Keybindings
bindkey -e
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey ' ' magic-space                           # do history expansion on space

# deleted text is added to the kill ring (clipboard), which allows us to paste it later with Ctrl + Y
bindkey '^[w' kill-region						  # alt + w : Delete text between mark and cursor. 
bindkey '^U' backward-kill-line                   # ctrl + U : Deletes everything from the cursor back to the start of the line.
bindkey '^[[3;5~' kill-word                       # ctrl + del : Deletes the word immediately to the right of the cursor.
bindkey '^[[3~' delete-char                       # delete: Ensure standard Delete key behaviour
bindkey '^H' backward-kill-word                   # Ctrl + Backspace: Deletes the word to the left of the cursor

bindkey '^[[1;5C' forward-word                    # ctrl + ->
bindkey '^[[1;5D' backward-word                   # ctrl + <-
bindkey '^[[5~' beginning-of-buffer-or-history    # page up
bindkey '^[[6~' end-of-buffer-or-history          # page down
bindkey '^[[H' beginning-of-line                  # home
bindkey '^[[F' end-of-line                        # end
bindkey '^[[Z' undo                               # shift + tab undo last action

# History Settings
HISTFILE=~/.histfile
HISTSIZE=50000
SAVEHIST=50000

setopt sharehistory          # Share history across shells (implies appendhistory & inc_append_history)
setopt hist_ignore_space     # Don't record commands starting with a space
setopt hist_ignore_all_dups  # Delete old duplicate entry if new one is typed
setopt hist_find_no_dups     # Do not display duplicates when searching history

# Completion & Globbing
setopt extendedglob          # Advanced pattern matching (#, ~, ^)
setopt globdots              # Include dotfiles in globbing
setopt autocd                # Auto cd when typing a directory path
setopt auto_param_slash      # Add trailing slash on directory parameter completion
setopt nocaseglob            # Case-insensitive matching
setopt numeric_glob_sort     # Logical numeric sorting

# Terminal & Shell Options
setopt interactive_comments       # Allow inline comments (#) in interactive shell
[[ -t 0 ]] && stty stop undef     # Disable Ctrl+S terminal freeze

#############################################

#yazi -> y shell wrapper that provides the ability to change the current working directory when exiting Yazi.
function y() {
	local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
	command yazi "$@" --cwd-file="$tmp"
	IFS= read -r -d '' cwd < "$tmp"
	if [ "$cwd" != "$PWD" ] && [ -d "$cwd" ]; then
		builtin cd -- "$cwd"
		command zoxide add "$cwd"  # Feeds the path to zoxide
	else
		builtin true
	fi
	command rm -f -- "$tmp"
}

# Smart ls/eza Aliases
if command -v eza >/dev/null 2>&1; then
    # eza is installed, use eza aliases
    alias ls='eza -F=always --icons=always'
    alias la='ls -a'                          # show hidden files
    alias l='ls -lgh'                         # long listing format
    alias ll='ls -lagh'                       # long listing with hidden files
    alias lss='ll -s size'                    # sort by size
    alias lsd='ll -s size --total-size'       # sort by size (eza only)
    alias lx='ll -s extension'                # sort by extension (eza only)
    alias lt='ll -lrs modified'               # sort by modified date
    alias lf="ll -f"                          # files only (eza only)
    alias ldir="ll -D"                        # directories only (eza only)
    alias lsg="ll --git --git-repos"          # git status (eza only)
else
    # eza is NOT installed, use standard ls aliases
    alias ls='ls --color=auto'
    alias la='ls -a'
    alias l='ls -lgh'
    alias ll='ls -lagh'
fi

# Change directory aliases
alias home='cd ~'
alias cd..='cd ..'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# cd into the old directory
alias bd='cd "$OLDPWD"'

#############################################

[[ -o interactive && -x /usr/bin/fastfetch ]] && fastfetch

# Shell integrations
eval "$(zoxide init --cmd cd zsh)"
eval "$(starship init zsh)"
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
