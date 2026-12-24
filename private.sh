#!/usr/bin/env bash
# Installs the private dotfiles if this machine's SSH key can read them.
# Otherwise skips them without failing.
set -euo pipefail

export DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
private="$(dirname "$DOTFILES")/dotfiles-private"
repo="${DOTFILES_PRIVATE_REPO:-git@github.com:aaachen/dotfiles-private.git}"

if [ ! -d "$private" ]; then
  if ! GIT_SSH_COMMAND="ssh -o BatchMode=yes -o ConnectTimeout=10" git clone -q "$repo" "$private" </dev/null; then
    echo "no access to the private dotfiles: skipped"
    exit 0
  fi
fi
"$private/install.sh"
