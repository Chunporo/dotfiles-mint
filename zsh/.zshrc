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
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'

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

# =============================================================================
# FUNCTIONS
# =============================================================================

# --- GitHub Subfolder Download ---
# Usage: git-download <github_url> [destination_dir]
# Example: git-download https://github.com/user/repo/tree/main/path/to/folder
git-download() {
    if [[ -z "$1" ]]; then
        echo "Usage: git-download <github_url> [destination_dir]"
        echo "Example: git-download https://github.com/user/repo/tree/main/path/to/folder"
        return 1
    fi

    local url="$1"
    local dest_dir="${2:-.}"
    
    # Convert to absolute path and normalize
    if [[ "${dest_dir}" != /* ]]; then
        dest_dir="${PWD}/${dest_dir}"
    fi
    dest_dir=$(cd "${dest_dir}" 2>/dev/null && pwd || echo "${dest_dir}")
    
    # Parse GitHub URL: https://github.com/owner/repo/tree/branch/path
    if [[ ! "$url" =~ 'https://github\.com/([^/]+)/([^/]+)/tree/([^/]+)/(.+)' ]]; then
        echo "Error: Invalid GitHub URL format"
        echo "Expected: https://github.com/owner/repo/tree/branch/path"
        return 1
    fi

    local owner="${match[1]}"
    local repo="${match[2]}"
    local branch="${match[3]}"
    local folder_path="${match[4]}"
    local repo_url="https://github.com/${owner}/${repo}.git"
    local folder_name=$(basename "${folder_path}")
    local final_dest="${dest_dir}/${folder_name}"
    
    echo "Downloading ${owner}/${repo}/${folder_path} (branch: ${branch})..."
    
    # Create temporary directory
    local temp_dir=$(mktemp -d)
    trap "rm -rf ${temp_dir}" EXIT
    
    # Try git sparse-checkout method
    if command -v git >/dev/null 2>&1; then
        echo "Using git sparse-checkout..."
        local success=0
        (
            cd "${temp_dir}"
            git init -q
            git remote add origin "${repo_url}"
            git config core.sparseCheckout true
            mkdir -p .git/info
            echo "${folder_path}/*" > .git/info/sparse-checkout
            
            if git fetch -q --depth=1 origin "${branch}" 2>/dev/null; then
                git checkout -q FETCH_HEAD 2>/dev/null
                
                if [[ -d "${folder_path}" ]]; then
                    mkdir -p "${dest_dir}"
                    if cp -r "${folder_path}" "${final_dest}" 2>/dev/null; then
                        if [[ -d "${final_dest}" ]]; then
                            echo "✓ Downloaded to: ${final_dest}"
                            exit 0
                        fi
                    fi
                fi
            fi
            exit 1
        )
        success=$?
        
        if [[ $success -eq 0 && -d "${final_dest}" ]]; then
            return 0
        fi
    fi
    
    echo "Error: Failed to download. Make sure git is installed."
    echo "Note: The folder path or branch might not exist."
    return 1
}

# --- GitHub Repository Initialization ---
# Usage: gh-repo-create [repo_name] [description]
# Example: gh-repo-create my-project "My awesome project"
# Creates a new public GitHub repo, initializes git if needed, and pushes initial commit
gh-repo-create() {
    # Check if gh CLI is installed
    if ! command -v gh >/dev/null 2>&1; then
        echo "Error: GitHub CLI (gh) is not installed."
        echo "Install it with: sudo apt install gh"
        return 1
    fi

    # Check if gh is authenticated
    if ! gh auth status >/dev/null 2>&1; then
        echo "Error: GitHub CLI is not authenticated."
        echo "Run: gh auth login"
        return 1
    fi

    # Get repo name from argument or current directory name
    local repo_name="${1:-$(basename "$PWD")}"
    
    # Get description from second argument
    local description="${2:-}"
    
    # Validate repo name (GitHub repo names must be alphanumeric, hyphens, underscores)
    if [[ ! "$repo_name" =~ ^[a-zA-Z0-9._-]+$ ]]; then
        echo "Error: Invalid repository name: $repo_name"
        echo "Repository names can only contain alphanumeric characters, dots, hyphens, and underscores."
        return 1
    fi

    # Check if git is already initialized
    if [[ ! -d ".git" ]]; then
        echo "Initializing git repository..."
        git init
    else
        echo "Git repository already initialized."
    fi

    # Check if there's already a remote named origin
    if git remote get-url origin >/dev/null 2>&1; then
        echo "Warning: Remote 'origin' already exists."
        echo "Current origin: $(git remote get-url origin)"
        read -q "?Continue anyway? (y/N): " && echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "Aborted."
            return 1
        fi
    fi

    # Create GitHub repository
    echo "Creating public GitHub repository: $repo_name"
    local gh_args=("--public" "--source=." "--remote=origin")
    
    if [[ -n "$description" ]]; then
        gh_args+=("--description" "$description")
    fi
    
    if ! gh repo create "$repo_name" "${gh_args[@]}"; then
        echo "Error: Failed to create GitHub repository."
        return 1
    fi

    # Check if there are any files to commit
    if [[ -z "$(git status --porcelain)" ]]; then
        echo "No files to commit. Creating initial README..."
        echo "# $repo_name" > README.md
        if [[ -n "$description" ]]; then
            echo "" >> README.md
            echo "$description" >> README.md
        fi
        git add README.md
    else
        echo "Staging all files..."
        git add .
    fi

    # Check if there's anything to commit
    if [[ -n "$(git status --porcelain)" ]]; then
        echo "Creating initial commit..."
        git commit -m "Initial commit"
    else
        echo "No changes to commit."
    fi

    # Determine default branch name
    local branch_name=$(git branch --show-current 2>/dev/null || echo "main")
    
    # Push to GitHub
    echo "Pushing to GitHub..."
    if git push -u origin "$branch_name"; then
        local repo_url=$(gh repo view "$repo_name" --json url -q .url)
        echo "✓ Repository created and pushed successfully!"
        echo "  URL: $repo_url"
    else
        echo "Error: Failed to push to GitHub."
        return 1
    fi
}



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
ZSH_HIGHLIGHT_STYLES[command]='fg=green'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[function]='fg=yellow'
ZSH_HIGHLIGHT_STYLES[alias]='fg=magenta'

# --- zsh-completions ---
# Additional completions are automatically loaded
# No additional configuration needed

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
