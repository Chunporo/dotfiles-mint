# ************************************************
# *      _                                       *
# *  ___| |__  _   _ _ __  _ __   ___  _ __ ___  *
# * / __| '_ \| | | | '_ \| '_ \ / _ \| '__/ _ \ *
# *| (__| | | | |_| | | | | |_) | (_) | | | (_) |*
# * \___|_| |_|\__,_|_| |_| .__/ \___/|_|  \___/ *
# *                       |_|                    *
# ************************************************


# =============================================================================
# ZSH Configuration File
# =============================================================================
# This file is organized into logical sections for easy maintenance.
# Sections are clearly marked with headers and separators.

# =============================================================================
# POWERLEVEL10K INSTANT PROMPT
# =============================================================================
# Must stay at the top of the file for instant prompt functionality.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# =============================================================================
# CORE ZSH SETTINGS
# =============================================================================

# --- History Configuration ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt EXTENDED_HISTORY          # Write history in ":start:elapsed;command" format
setopt SHARE_HISTORY             # Share history between all sessions
setopt HIST_EXPIRE_DUPS_FIRST    # Expire duplicate entries first when trimming
setopt HIST_IGNORE_DUPS          # Don't record an entry that was just recorded again
setopt HIST_IGNORE_ALL_DUPS      # Delete old recorded entry if new entry is duplicate
setopt HIST_FIND_NO_DUPS         # Do not display a line previously found
setopt HIST_IGNORE_SPACE         # Don't record an entry starting with a space
setopt HIST_SAVE_NO_DUPS         # Don't write duplicate entries in history file
setopt HIST_REDUCE_BLANKS        # Remove superfluous blanks before recording

# --- ZSH Options ---
setopt AUTO_CD                   # Auto changes to directory without typing cd
setopt AUTO_PUSHD                # Push old directory onto stack on cd
setopt PUSHD_IGNORE_DUPS         # Do not store duplicates in the stack
setopt PUSHD_SILENT              # Do not print directory stack after pushd/popd
# setopt CORRECT                   # Spelling correction for commands (disabled)
setopt INTERACTIVE_COMMENTS      # Allow comments in interactive shell
setopt NO_BEEP                   # Don't beep on error

# =============================================================================
# KEY BINDINGS
# =============================================================================

# --- Word Boundaries Configuration ---
# Define what characters are considered part of a word
# By removing special characters from WORDCHARS, word deletion will stop at them
# This makes word deletion stop at special characters (., -, _, /, etc.)
# Only alphanumeric characters are treated as part of words
WORDCHARS=''

# --- Word Deletion ---
# These will now delete up to special characters, not whole words
# Ctrl+Backspace: Delete word backward (stops at special chars)
bindkey '^H' backward-delete-word
# Alt+Backspace: Delete word backward (alternative)
bindkey '\e^?' backward-delete-word
# Ctrl+Delete: Delete word forward (stops at special chars)
bindkey '^[[3;5~' delete-word
# Alt+Delete: Delete word forward (alternative)
bindkey '\e[3;3~' delete-word

# --- Word Navigation ---
# These will also stop at special characters
# Ctrl+Left/Right: Move by word (stops at special chars)
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
# Alt+Left/Right: Move by word (alternative)
bindkey '\e[1;3D' backward-word
bindkey '\e[1;3C' forward-word

# =============================================================================
# COMPLETION SYSTEM
# =============================================================================

autoload -Uz compinit

# --- Completion Styles ---
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' special-dirs true

# --- Process Completion ---
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'
zstyle ':completion:*:*:*:*:processes' command "ps -u $USER -o pid,user,comm -w -w"

# --- Completion Caching ---
if [[ -n ${ZSH_VERSION} ]]; then
    zstyle ':completion:*' use-cache on
    zstyle ':completion:*' cache-path "$HOME/.zcache"
    compinit
fi

# =============================================================================
# ALIASES
# =============================================================================

# --- File System ---
alias ls='eza --color=auto --icons=always'
alias ll='eza -lh --color=auto --icons=always'
alias la='eza -lah --color=auto --icons=always'
alias l='eza --color=auto --classify=auto --icons=always'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

# --- Text Search ---
alias grep='rg --color=auto'
alias egrep='rg --color=auto --pcre2'
alias fgrep='rg --color=auto --fixed-strings'

# --- Safety (Interactive Prompts) ---
alias cp='cp -i'
alias mv='mv -i'
alias rm='rm -i'

# --- Package Management ---
alias ins='sudo nala install'
alias rem='sudo nala purge'
alias upgrade='sudo nala update && sudo nala upgrade'
alias clean='sudo nala autoremove && sudo nala autopurge'

# --- Development Tools ---
alias ag='antigravity'
alias cu='cursor'
alias pbcopy='xclip -selection clipboard'

# --- Configuration Management ---
alias re='source ~/.config/zsh/.zshrc'


alias pipi="uv pip install"

# --- Open zsh config ---
alias zshconfig="ag ~/.config/zsh/.zshrc"

# =============================================================================
# FUNCTIONS
# =============================================================================

# --- Load Scripts from scripts directory ---
# Automatically loads all .zsh files from the scripts directory
if [[ -d "$HOME/.config/zsh/scripts" ]]; then
    for script in "$HOME/.config/zsh/scripts"/*.zsh; do
        if [[ -r "$script" ]]; then
            source "$script"
        fi
    done
    unset script
fi



# =============================================================================
# ENVIRONMENT VARIABLES
# =============================================================================

# --- Editor ---
export EDITOR='nvim'
export VISUAL='nvim'

# --- Input Method (Fcitx) ---
export GTK_IM_MODULE=fcitx
export QT_IM_MODULE=fcitx
export XMODIFIERS=@im=fcitx

# --- PATH Configuration ---
# PNPM
export PNPM_HOME="/home/aoi/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# Local binaries and system binaries
export PATH="$HOME/.local/bin:/usr/local/sbin:$PATH"

# Spicetify
export SPICETIFY_INSTALL="$HOME/.spicetify"
export PATH="$PATH:$HOME/.spicetify"

# Rust
export PATH="/home/aoi/.local/share/cargo/bin:$PATH"
# =============================================================================
# THEME & PLUGINS
# =============================================================================

# --- Powerlevel10k Theme ---
source ~/powerlevel10k/powerlevel10k.zsh-theme
export POWERLEVEL9K_CONFIG_FILE="$HOME/.config/p10k/p10k.zsh"
[[ ! -f "$POWERLEVEL9K_CONFIG_FILE" ]] || source "$POWERLEVEL9K_CONFIG_FILE"

# --- Antidote Plugin Manager ---
source ~/.antidote/antidote.zsh
zsh_plugins="$HOME/.config/zsh/.zsh_plugins.txt"
antidote load "$zsh_plugins"

# =============================================================================
# PLUGIN CONFIGURATIONS
# =============================================================================

# --- zsh-autosuggestions ---
# Color for suggestions (default is gray)
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
# Default key bindings:
#   - Right arrow or End: Accept suggestion
#   - Ctrl+Right arrow: Accept word
#   - Alt+Right arrow: Accept word

# --- zsh-syntax-highlighting ---
# Note: This plugin MUST be loaded last (ensured by order in .zsh_plugins.txt)
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern cursor root line)
# ZSH_HIGHLIGHT_STYLES[command]='fg=green'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[function]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[alias]='fg=magenta'

# --- zsh-completions ---
# Additional completions are automatically loaded
# No additional configuration neededa

# --- fzf (Fuzzy Finder) ---
# Setup fzf key bindings and fuzzy completion (system installation)
[[ $- == *i* ]] && source /usr/share/doc/fzf/examples/completion.zsh
source /usr/share/doc/fzf/examples/key-bindings.zsh

# fzf default options
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border --preview "echo {}" --preview-window=down:3:hidden:wrap --bind "?:toggle-preview"'

# Use fd (if available) or find for better performance
if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
else
    export FZF_DEFAULT_COMMAND='find . -type f -not -path "*/\.git/*"'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='find . -type d -not -path "*/\.git/*"'
fi

# =============================================================================
# END OF CONFIGURATION
# =============================================================================

# Organized Zsh Configuration
# Main entry point that loads all configuration from $HOME/.zsh/

# Source the main zsh configuration
# source $HOME/.zsh/init.zsh

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$('/home/aoi/miniforge3/bin/conda' 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "/home/aoi/miniforge3/etc/profile.d/conda.sh" ]; then
        . "/home/aoi/miniforge3/etc/profile.d/conda.sh"
    else
        export PATH="/home/aoi/miniforge3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<


# >>> mamba initialize >>>
# !! Contents within this block are managed by 'mamba shell init' !!
export MAMBA_EXE='/home/aoi/miniforge3/bin/mamba';
export MAMBA_ROOT_PREFIX='/home/aoi/miniforge3';
__mamba_setup="$("$MAMBA_EXE" shell hook --shell zsh --root-prefix "$MAMBA_ROOT_PREFIX" 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__mamba_setup"
else
    alias mamba="$MAMBA_EXE"  # Fallback on help from mamba activate
fi
unset __mamba_setup
# <<< mamba initialize <<<
