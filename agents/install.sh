#!/usr/bin/env bash
# Links skills and rules into ~/.claude and installs plugins. Safe to re-run.
# Usage: install.sh [agents-dir]   (default: this folder)
set -euo pipefail
shopt -s nullglob

src_dir="$(cd "${1:-$(dirname "${BASH_SOURCE[0]}")}" && pwd)"
claude_dir="$HOME/.claude"
backup="$claude_dir/dotfiles-backup-$(date +%Y%m%d%H%M%S)"

link () {  # link <source> <skills|rules>
  local src="$1" kind="$2" name dest
  name="$(basename "$src")"; dest="$claude_dir/$kind/$name"
  mkdir -p "$claude_dir/$kind"
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    mkdir -p "$backup/$kind"
    mv "$dest" "$backup/$kind/$name"
    echo "backed up $dest to $backup/$kind/$name"
  fi
  ln -sfn "$src" "$dest"
  echo "linked $kind/$name"
}

for s in "$src_dir"/skills/*/; do link "${s%/}" skills; done
for r in "$src_dir"/rules/*.md; do link "$r" rules; done

# Clear links to skills and rules that were renamed or deleted in this folder
for l in "$claude_dir"/skills/* "$claude_dir"/rules/*; do
  if [ -L "$l" ] && [ ! -e "$l" ]; then
    case "$(readlink "$l")" in
      "$src_dir"/*) rm "$l"; echo "removed dead link $l" ;;
    esac
  fi
done

# Skills that aren't in any repo yet ("synced" is managed by claude.ai)
for s in "$claude_dir"/skills/*/; do
  s="${s%/}"
  if [ ! -L "$s" ] && [ "$(basename "$s")" != synced ]; then
    echo "NOT TRACKED: $s (move it into an agents/skills folder)"
  fi
done

[ -f "$src_dir/plugins.txt" ] || exit 0
if ! command -v claude >/dev/null 2>&1; then
  echo "claude isn't installed: skipped plugins. Install it and re-run."
  exit 0
fi
installed="$(claude plugin list </dev/null 2>/dev/null || true)"
while read -r plugin source; do
  case "$plugin" in ''|'#'*) continue ;; esac
  if grep -qF "$plugin" <<<"$installed"; then
    echo "plugin $plugin already installed"; continue
  fi
  if [ "$source" != "-" ]; then
    claude plugin marketplace add "$source" </dev/null || true
  fi
  claude plugin install "$plugin" </dev/null || echo "FAILED: plugin $plugin"
done < "$src_dir/plugins.txt"
