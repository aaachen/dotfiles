# functions

function mkcd {
  last=$(eval "echo \$$#")
  if [ ! -n "$last" ]; then
    echo "Enter a directory name"
  elif [ -d $last ]; then
    echo "\`$last' already exists"
  else
    mkdir $@ && cd $last
  fi
}

function rgvim {
    choice=$(rg -il $@ | fzf -0 -1 --ansi --preview "cat {}")
    [[ ! -z "$choice" ]] && vim "+/"$@ $choice
}

# Only while inside ~/dotfiles: `git pull` also pulls dotfiles-private.
# Not a git hook, because those don't run when dotfiles itself is up to date.
_dotfiles_git () {
  command git "$@" || return
  [[ "$1" == pull ]] || return 0
  # makes git commit here run save.sh, in case install.sh hasn't been run
  command git -C ~/dotfiles config core.hooksPath git-hooks
  if [[ -d ~/dotfiles-private/.git ]]; then
    echo "dotfiles-private:"
    command git -C ~/dotfiles-private pull --ff-only
  fi
}

# turn it on when entering ~/dotfiles, off when leaving
_dotfiles_git_toggle () {
  if [[ "${PWD:A}/" == "${HOME:A}/dotfiles/"* ]]; then
    git () { _dotfiles_git "$@" }
  elif [[ "${functions[git]}" == *_dotfiles_git* ]]; then
    unfunction git
  fi
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _dotfiles_git_toggle
_dotfiles_git_toggle
