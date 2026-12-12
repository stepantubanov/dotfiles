# -------------------------------------------------------------------
# Fast two-line prompt
#
#   ~/src/project main*? [rebase] 4.2s ✦1 [130]
#   ❯
#
# - Branch is read straight from .git/HEAD (no fork), so the prompt
#   draws immediately.
# - `git status` runs in the background; changes (*) and untracked
#   files (?) fill in when it finishes.
# - Duration is shown for commands that took 2s or more.
# - Branch names are never evaluated (no prompt_subst).
# -------------------------------------------------------------------

zmodload zsh/datetime
autoload -Uz add-zsh-hook

typeset -g _p_gitdir= _p_branch= _p_action= _p_git= _p_fd= _p_start= _p_took=
typeset -g _p_gap=0   # blank line before the prompt (not on the first one)

# Find the git dir by walking up from $PWD and read HEAD, without forking.
_p_find_git() {
  _p_gitdir= _p_branch= _p_action=
  local d=$PWD g line
  while :; do
    if [[ -d $d/.git ]]; then
      g=$d/.git; break
    elif [[ -f $d/.git ]]; then   # worktree or submodule
      read -r line < $d/.git
      g=${line#gitdir: }
      [[ $g == /* ]] || g=$d/$g
      break
    fi
    [[ $d == / ]] && return
    d=${d:h}
  done
  _p_gitdir=$g

  local head
  if read -r head < $g/HEAD 2>/dev/null; then
    case $head in
      'ref: refs/heads/.invalid') ;;    # reftable: async status fills it in
      'ref: refs/heads/'*) _p_branch=${head#ref: refs/heads/} ;;
      *) _p_branch=${head[1,7]} ;;      # detached: short sha
    esac
  fi

  if [[ -d $g/rebase-merge || -d $g/rebase-apply ]]; then _p_action=rebase
  elif [[ -f $g/MERGE_HEAD ]];       then _p_action=merge
  elif [[ -f $g/CHERRY_PICK_HEAD ]]; then _p_action=cherry-pick
  elif [[ -f $g/REVERT_HEAD ]];      then _p_action=revert
  elif [[ -f $g/BISECT_LOG ]];       then _p_action=bisect
  fi
}

# Runs in the background. Prints: <branch> <flags>
_p_git_worker() {
  builtin cd -q -- $1 2>/dev/null || return
  local line branch= dirty= untracked=
  git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null |
  while IFS= read -r line; do
    case $line in
      '# branch.head '*) branch=${line#\# branch.head } ;;
      '? '*)             untracked='?' ;;
      [12u]' '*)         dirty='*' ;;
    esac
  done
  [[ -n $branch ]] && print -r -- "$branch $dirty$untracked"
}

_p_git_done() {
  local fd=$1 b f
  IFS=' ' read -r -u $fd b f
  zle -F $fd
  exec {fd}<&-
  _p_fd=

  if [[ -n $b ]]; then
    [[ $b == '(detached)' ]] || _p_branch=$b
    local s=
    [[ $f == *\** ]] && s+='%F{214}*'
    [[ $f == *\?* ]] && s+='%F{red}?'
    _p_git=${s:+ $s}
  fi
  _p_render
  zle reset-prompt
}

_p_git_async() {
  if [[ -n $_p_fd ]]; then           # drop a still-running worker
    zle -F $_p_fd 2>/dev/null
    exec {_p_fd}<&-
    _p_fd=
  fi
  [[ -n $_p_gitdir ]] || return
  exec {_p_fd}< <(_p_git_worker $PWD)
  zle -F $_p_fd _p_git_done
}

_p_render() {
  local l='%B%F{214}%(4~|…/%3~|%~)%f%b'
  [[ -n $SSH_CONNECTION ]] && l="%F{8}%n@%m%f $l"
  if [[ -n $_p_gitdir ]]; then
    l+=" %F{214}${_p_branch//\%/%%}$_p_git%f"
    [[ -n $_p_action ]] && l+=" %F{red}[$_p_action]%f"
  fi
  [[ -n $_p_took ]] && l+=" %F{yellow}$_p_took%f"
  l+='%(1j. %F{cyan}✦%j%f.)%(?.. %F{red}[%?]%f)'
  PROMPT="$l"$'\n''%F{214}%(!.#.❯)%f '
}

_p_preexec() {
  _p_start=$EPOCHREALTIME
  [[ $2 == (clear|reset)* ]] && _p_gap=0   # no blank line at the top of a cleared screen
}

_p_precmd() {
  (( _p_gap )) && print
  _p_gap=1

  _p_took=
  if [[ -n $_p_start ]]; then
    local -F e=$(( EPOCHREALTIME - _p_start ))
    _p_start=
    if (( e >= 2 )); then
      local -i s=e h m
      (( h = s / 3600, m = s % 3600 / 60, s = s % 60 ))
      if   (( h )); then _p_took="${h}h${m}m${s}s"
      elif (( m )); then _p_took="${m}m${s}s"
      else printf -v _p_took '%.1fs' e
      fi
    fi
  fi

  local prev=$_p_gitdir
  _p_find_git
  [[ $_p_gitdir == $prev ]] || _p_git=   # new repo: drop stale status
  _p_render
  _p_git_async
}

setopt no_prompt_subst
add-zsh-hook preexec _p_preexec
add-zsh-hook precmd _p_precmd
