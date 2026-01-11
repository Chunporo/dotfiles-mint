# =============================================================================
# GitHub Subfolder Download Function
# =============================================================================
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

