# -------------------------------------------------------------------
# Shell configuration
# -------------------------------------------------------------------

HISTFILE=~/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

setopt no_list_beep
setopt ignore_eof

setopt hist_verify
setopt inc_append_history_time
setopt hist_ignore_all_dups
setopt hist_reduce_blanks
setopt extended_history
setopt hist_ignore_space   # " cmd" stays out of history

autoload -Uz compinit && compinit
setopt complete_in_word
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'

# Vi mode: Esc for command mode
bindkey -v
KEYTIMEOUT=1   # Esc switches modes after 10ms instead of 400ms

# Backspace, Ctrl-W and Ctrl-U also delete text from before this insert
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word
bindkey -M viins '^U' backward-kill-line

# Keep a few emacs keys in insert mode
bindkey -M viins '^A' beginning-of-line
bindkey -M viins '^E' end-of-line
bindkey -M viins '^K' kill-line

# Command mode colors the text being edited; it's back to normal once run
_vi_color() {
  zle_highlight=(${zle_highlight:#default:*})
  [[ $KEYMAP == vicmd && $1 != reset ]] && zle_highlight+=(default:fg=214)
  zle -R
}
_vi_color_reset() { _vi_color reset }
autoload -Uz add-zle-hook-widget
add-zle-hook-widget keymap-select _vi_color
add-zle-hook-widget line-init _vi_color_reset
add-zle-hook-widget line-finish _vi_color_reset

# Up/Down (and k/j in command mode) search history for lines starting
# with what's typed
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
for km in viins vicmd; do
  bindkey -M $km '^[[B' down-line-or-beginning-search
  bindkey -M $km '^[OB' down-line-or-beginning-search
done
unset km
bindkey -M viins '^[[A' up-line-or-beginning-search
bindkey -M viins '^[OA' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search

# At a continuation prompt (after "\" + Enter), Up/k pulls the earlier
# lines back in so the whole command can be edited
zstyle ':zle:up-line-or-beginning-search' edit-buffer yes

# Pulling lines back in restarts editing in insert mode; when it was
# done from command mode, return to command mode
typeset -gi _vi_stay_cmd=0
_vi_cmd_up() {
  [[ -n $PREBUFFER ]] && _vi_stay_cmd=1
  up-line-or-beginning-search
}
_vi_resume_cmd() {
  (( _vi_stay_cmd )) || return
  _vi_stay_cmd=0
  zle vi-cmd-mode
}
zle -N _vi_cmd_up
add-zle-hook-widget line-init _vi_resume_cmd
bindkey -M vicmd 'k'    _vi_cmd_up
bindkey -M vicmd '^[[A' _vi_cmd_up
bindkey -M vicmd '^[OA' _vi_cmd_up

# v (command mode) or Ctrl-X Ctrl-E (insert mode) opens the command line
# in $EDITOR; it comes back unexecuted
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'v'    edit-command-line
bindkey -M viins '^X^E' edit-command-line

unsetopt correct
unsetopt correct_all

# set title to current directory
autoload -Uz add-zsh-hook
_set_title() { print -Pn "\e]0;%~\a" }
[[ $TERM == dumb ]] || add-zsh-hook precmd _set_title

alias q="exit"

# decode a JWT's header and payload from stdin
jwtd() {
  jq -R 'split(".") | .[0:2] | map(gsub("-";"+") | gsub("_";"/") | @base64d | fromjson)'
}

[[ -r ~/.zshrc-os ]] && source ~/.zshrc-os

export CLICOLOR=1
export LANG=en_US.UTF-8

export FZF_DEFAULT_COMMAND="rg --files --hidden --glob '!.git'"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"

# Ctrl-R history, Ctrl-T files, Alt-C cd
(( $+commands[fzf] )) && [[ -t 0 ]] && source <(fzf --zsh)

source ~/.zsh/prompt.zsh
