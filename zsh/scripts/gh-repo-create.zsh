# =============================================================================
# GitHub Repository Initialization Function
# =============================================================================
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

