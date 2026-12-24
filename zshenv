# https://unix.stackexchange.com/questions/71253/what-should-shouldnt-go-in-zshenv-zshrc-zlogin-zprofile-zlogout
# .zshenv contains exported variables that should be available to other programs.
# For example, $PATH, $EDITOR, and $PAGER are often set in .zshenv.
# You can set $ZDOTDIR in .zshenv to specify an alternative location for the rest of your zsh configuration.

# The load order is: 
# .zshenv → [.zprofile if login] → [.zshrc if interactive] → [.zlogin if login] → [.zlogout sometimes]

# rust cargo bin
export PATH=$PATH:$HOME/.cargo/bin

# custom user commands
export PATH=$PATH:$HOME/bin
export PATH=$PATH:$HOME/bin/stow
export PATH="$PATH:$HOME/.local/bin"
export PATH=$HOME/.npm-global/bin:$PATH
export PATH="$PATH:$HOME/.lmstudio/bin"

# Obsidian
export f="$HOME/Documents/forest"
export fu="$HOME/Documents/forest/Utilities"
export fimg="$HOME/Documents/forest/Utilities/Images"

# Config
export c="$HOME/.config"
export hc="$HOME/.config/hypr"

# Workspace
export w="$HOME/workspace"

# https://github.com/keybase/keybase-issues/issues/2798
export GPG_TTY=$(tty)

# Models
if [ -d /mnt/models ]; then
    export HF_HUB_CACHE="/mnt/models/hf"
fi
# export OLLAMA_MODELS="/mnt/models"
