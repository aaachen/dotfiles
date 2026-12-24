#!/usr/bin/env bash
# Commit and push dotfiles and dotfiles-private together.
# Usage: ./save.sh [-y] "message"     (-y skips the question)
# A plain `git commit` in dotfiles runs this too, see git-hooks/post-commit.
set -euo pipefail

yes='' hook='' msg=''
for arg in "$@"; do
  case "$arg" in
    -y) yes=1 ;;
    --hook) hook=1 ;;  # dotfiles is already committed, leave the rest of it alone
    *) msg="$arg" ;;
  esac
done
[ -n "$msg" ] || { echo "Usage: ./save.sh [-y] \"message\""; exit 1; }

# git points these at dotfiles while a hook runs, which would break the other repo
unset $(git rev-parse --local-env-vars)
export DOTFILES_SAVING=1  # stops the hook from calling this again

public="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
private="$(dirname "$public")/dotfiles-private"

repos=()
[ -d "$private/.git" ] && repos+=("$private")
repos+=("$public")

ahead () { git -C "$1" rev-list --count '@{u}..HEAD'; }
to_commit () {
  [ -n "$hook" ] && [ "$1" = "$public" ] && return 1
  [ -n "$(git -C "$1" status --porcelain)" ]
}

todo=''
for repo in "${repos[@]}"; do
  label="$(basename "$repo")"; [ "$repo" = "$public" ] && label="$label (PUBLIC)"
  if to_commit "$repo"; then
    todo=1; echo "$label: will commit"; git -C "$repo" status --short
  fi
  if [ "$(ahead "$repo")" != 0 ]; then
    todo=1; echo "$label: will push"; git --no-pager -C "$repo" log --oneline '@{u}..HEAD'
  fi
done
[ -n "$todo" ] || { echo "nothing to commit or push"; exit 0; }

if [ -z "$yes" ]; then
  if ! { : </dev/tty; } 2>/dev/null; then
    echo "No terminal to ask in, so nothing was saved. Run: $public/save.sh -y \"message\""
    [ -n "$hook" ] && exit 0 || exit 1
  fi
  read -r -p "Save as \"$msg\"? [y/N] " answer </dev/tty
  case "$answer" in y|Y|yes) ;; *) echo "stopped, nothing pushed"; exit 0 ;; esac
fi

for repo in "${repos[@]}"; do
  if to_commit "$repo"; then
    git -C "$repo" add -A
    git -C "$repo" commit -q -m "$msg"
  fi
  if [ "$(ahead "$repo")" != 0 ]; then
    # if the other machine pushed first, put our commits on top and try again
    git -C "$repo" push -q 2>/dev/null || {
      git -C "$repo" pull -q --rebase --autostash
      git -C "$repo" push -q
    }
    echo "$(basename "$repo"): pushed $(git -C "$repo" log -1 --format='%h %s')"
  fi
done
