#!/usr/bin/env bash
# Downloads Oh my tmux! to ~/.tmux, or updates it. My settings are in tmux.conf.local.
set -euo pipefail

if [ ! -e "$HOME/.tmux" ]; then
  echo "Installing Oh my tmux!"
  git clone -q --depth 1 https://github.com/gpakosz/.tmux.git "$HOME/.tmux" || echo "couldn't download Oh my tmux!"
elif [ -d "$HOME/.tmux/.git" ]; then
  git -C "$HOME/.tmux" pull -q --ff-only || echo "couldn't update Oh my tmux!, using the current copy"
fi

if [ ! -f "$HOME/.tmux/.tmux.conf" ]; then
  echo "~/.tmux isn't Oh my tmux!, skipped tmux"
  exit 0
fi
if [ -e "$HOME/.tmux.conf" ] && [ ! -L "$HOME/.tmux.conf" ]; then
  mv "$HOME/.tmux.conf" "$HOME/.tmux.conf.backup.$(date +%Y%m%d%H%M%S)"
  echo "backed up existing ~/.tmux.conf"
fi
ln -sfn "$HOME/.tmux/.tmux.conf" "$HOME/.tmux.conf"
echo "linked ~/.tmux.conf"
