#!/usr/bin/env bash
# Pulls both dotfiles repos, re-links everything, and reports what isn't pushed.
# Never commits or pushes.
set -uo pipefail

main () {
  local public private repo link target changes ahead
  public="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  private="$(dirname "$public")/dotfiles-private"

  for repo in "$public" "$private"; do
    [ -d "$repo/.git" ] || continue
    git -C "$repo" pull -q --ff-only || echo "!! couldn't pull $repo, see above"
  done

  "$public/agents/install.sh"
  "$public/private.sh"

  # Clear links to skills and rules that were renamed or deleted in the repos
  for link in "$HOME"/.claude/skills/* "$HOME"/.claude/rules/*; do
    [ -L "$link" ] && [ ! -e "$link" ] || continue
    target="$(readlink "$link")"
    case "$target" in
      "$public"/*|"$private"/*) rm "$link"; echo "removed dead link $link" ;;
    esac
  done

  echo
  for repo in "$public" "$private"; do
    [ -d "$repo/.git" ] || continue
    changes="$(git -C "$repo" status --porcelain)"
    ahead="$(git -C "$repo" rev-list --count '@{u}..HEAD' 2>/dev/null || echo '?')"
    if [ -z "$changes" ] && [ "$ahead" = 0 ]; then
      echo "$(basename "$repo"): clean"
    else
      echo "$(basename "$repo"): $ahead unpushed commit(s), uncommitted:"
      echo "${changes:-  none}"
    fi
  done
}

main "$@"; exit
