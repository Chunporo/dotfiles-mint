# Inside ~/.config/spaceship.zsh

SPACESHIP_CHAR_SYMBOL="🚀 "
SPACESHIP_PROMPT_ADD_NEWLINE=false
# SPACESHIP_PROMPT_SEPARATE_LINE=false

# Remove any prefixes/suffixes that add spacing
# SPACESHIP_PROMPT_PREFIXES_SHOW=false
# SPACESHIP_PROMPT_SUFFIXES_SHOW=false

# Customizing for your uv + pnpm workflow
# Note: pnpm is not a built-in spaceship section, using node/package instead
SPACESHIP_PROMPT_ORDER=(
  time user dir host git 
  node python package
  line_sep char
)

# Display time
SPACESHIP_TIME_SHOW=true

# Display username always
SPACESHIP_USER_SHOW=always

# Do not truncate path in repos
SPACESHIP_DIR_TRUNC_REPO=false