#!/usr/bin/env zsh

# Safe to re-run: on a new machine, or any time to pick up changes.
# Usage: ./install.sh [--apps]

set -e
cd "${0:A:h}"

# each one is linked to ~/.<name>
FILES=(vim vim/vimrc zsh/zshenv zsh/zshrc tmux/tmux.conf.local)

info () {
  printf "\r  [ \033[00;34m..\033[0m ] $@\n"
}

success () {
  printf "\r\033[2K  [ \033[00;32mOK\033[0m ] $@\n"
}

error () {
  printf "\r\033[2K  [\033[0;31mFAIL\033[0m] $@\n"
}

# link ~/.<name> to $1, e.g. ~/.zshrc to zsh/zshrc
function link () {
    local filename=$1
    if [[ ! -e $filename ]]; then
        error "$filename to be linked doesn't exist"
        exit 1
    fi

    local linkname="$HOME/.${filename:t}"
    # backup files that are not symlinks before (potentially?) overwriting them 
    # Special handling for zshrc: backup if it exists
    if [[ ${filename:t} == "zshrc" ]] && [[ -e $linkname ]] && [[ ! -L $linkname ]]; then
        local timestamp=$(date +%Y%m%d%H%M%S)
        mv "$linkname" "$linkname.backup.$timestamp"
        info "backed up existing $linkname to $linkname.backup.$timestamp"
    elif [[ -e $linkname ]] && [[ ! -L $linkname ]]; then
        error "$linkname exists and is not a symlink"
        exit 1
    fi

    # override any existing symlinks, don't follow dir
    ln -sfn $PWD/$filename $linkname
    success "created $linkname symlink"
}

# pull both repos, then restart in case this script changed
PRIVATE="${PWD:h}/dotfiles-private"
PRIVATE_REPO="git@github.com:aaachen/dotfiles-private.git"

if [[ -z "$DOTFILES_PULLED" ]]; then
    info "pulling dotfiles..."
    git pull -q --ff-only || error "couldn't pull dotfiles, using the local copy"
    if [[ -d "$PRIVATE" ]]; then
        git -C "$PRIVATE" pull -q --ff-only || error "couldn't pull dotfiles-private, using the local copy"
    elif ! GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10" git clone -q "$PRIVATE_REPO" "$PRIVATE" </dev/null; then
        info "no access to dotfiles-private, skipping it"
    fi
    DOTFILES_PULLED=1 exec ./install.sh "$@"
fi

# make a plain git commit here run save.sh (hooks aren't cloned with the repo)
git config core.hooksPath git-hooks

# install sub modules
# let vim plug install the vim dependencies
for FILE in */install.sh; do
    info "running $FILE..."
    ./$FILE
done

# manage apps, may ask for sudo
if [[ "$1" == "--apps" ]]; then
    info "running manage_apps.py..."
    ./manage_apps.py
else
    info "skipped apps, use ./install.sh --apps to install them"
fi

# link
info "linking ${(j: :)FILES}..."
for FILE in ${FILES[@]}
do
    link $FILE
done

# private dotfiles
if [[ -x "$PRIVATE/install.sh" ]]; then
    info "running dotfiles-private/install.sh..."
    DOTFILES="$PWD" "$PRIVATE/install.sh"
fi

check_shell () {
  local current_shell
  if [[ "$(uname)" == "Darwin" ]]; then # macOS has no getent
    current_shell=$(dscl . -read "/Users/$USER" UserShell | awk '{print $2}')
  else
    current_shell=$(getent passwd "$USER" | cut -d: -f7)
  fi
  if [[ "$current_shell" != */zsh ]]; then
    info "Default shell is $current_shell, not zsh. You can change it with:"
    info "  chsh -s $(which zsh)"
  else
    success "Default shell is zsh."
  fi
}

check_shell

# say what still needs committing or pushing
for REPO in "$PWD" "$PRIVATE"; do
    [[ -d "$REPO/.git" ]] || continue
    changes="$(git -C "$REPO" status --short)"
    ahead="$(git -C "$REPO" rev-list --count '@{u}..HEAD' 2>/dev/null || echo '?')"
    if [[ -z "$changes" && "$ahead" == 0 ]]; then
        success "${REPO:t}: nothing to commit or push"
    else
        info "${REPO:t}: $ahead unpushed commit(s), uncommitted changes:"
        print -r -- "${changes:-none}"
    fi
done
