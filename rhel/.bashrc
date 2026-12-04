# ~/.bashrc for a RHEL box where zsh isn't an option, ported from ~/.zshrc.
# zsh/oh-my-zsh are not an option there, so this keeps the same PATH,
# aliases and tools in bash, plus a robbyrussell-style prompt. Every tool is
# guarded so a missing one never breaks the shell. WSL-only parts (Windows
# PATH entries, wslview) are dropped.

# RHEL's system defaults (umask, /etc/profile.d, bash-completion)
if [ -f /etc/bashrc ]; then
  . /etc/bashrc
fi

# --- PATH ------------------------------------------------------------------
# prepend a folder once, only if it exists
path_prepend() {
  [ -d "$1" ] || return 0

  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}

export GOPATH="$HOME/go"
path_prepend /usr/local/go/bin
path_prepend "$GOPATH/bin"
path_prepend "$HOME/.local/go/bin"
path_prepend "$HOME/.local/bin"

export EDITOR=nvim
export VISUAL=nvim

# --- nvm, lazily: node/npm work at once (the newest node goes on PATH
# directly); nvm itself only loads the first time you type `nvm`
export NVM_DIR="$HOME/.nvm"
_nd="$(ls -d "$NVM_DIR"/versions/node/*/ 2>/dev/null | sort -V | tail -n1)"

if [ -n "$_nd" ]; then
  path_prepend "${_nd%/}/bin"
fi

unset _nd

nvm() {
  unset -f nvm

  if [ -s "$NVM_DIR/nvm.sh" ]; then
    . "$NVM_DIR/nvm.sh"
  fi

  if [ -s "$NVM_DIR/bash_completion" ]; then
    . "$NVM_DIR/bash_completion"
  fi

  nvm "$@"
}

if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi

export PATH

# --- SDKMAN (only if installed) --------------------------------------------
export SDKMAN_DIR="$HOME/.sdkman"

if [ -s "$SDKMAN_DIR/bin/sdkman-init.sh" ]; then
  . "$SDKMAN_DIR/bin/sdkman-init.sh"
fi

export UV_PYTHON_PREFERENCE=only-system

# everything below is for interactive shells only
case $- in
  *i*) ;;
  *) return ;;
esac

# --- history and globbing (zsh-like) ---------------------------------------
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend cmdhist checkwinsize
# zsh's extended_glob: extglob + ** recursion
shopt -s extglob globstar
# typing a directory name cds into it, like oh-my-zsh's auto_cd
shopt -s autocd 2>/dev/null

# bash-completion, if /etc/bashrc didn't load it already
if ! declare -F _completion_loader >/dev/null && [ -f /usr/share/bash-completion/bash_completion ]; then
  . /usr/share/bash-completion/bash_completion
fi

# --- aliases ---------------------------------------------------------------
alias ..='cd ..'
alias ...='cd ../..'
# --no-group: your name once, not twice
alias ls='ls -lah --no-group --group-directories-first --color=auto'
alias bashrc='nvim ~/.bashrc'

# RHEL names it bat (Ubuntu: batcat)
if command -v bat >/dev/null 2>&1; then
  alias cat='bat'
elif command -v batcat >/dev/null 2>&1; then
  alias bat='batcat'
  alias cat='batcat'
fi

if command -v tree >/dev/null 2>&1; then
  alias tree='tree --dirsfirst'
fi

# oh-my-zsh's git plugin: the aliases you're most likely to reach for
alias g='git'
alias gst='git status'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit -v'
alias gcm='git commit -m'
alias gco='git checkout'
alias gsw='git switch'
alias gd='git diff'
alias gl='git pull'
alias gp='git push'
alias glog='git log --oneline --decorate --graph'

# open files with the desktop's default app
open() {
  if command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$1" >/dev/null 2>&1 &
  else
    gio open "$1"
  fi
}

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash)"
fi

if command -v vivid >/dev/null 2>&1; then
  _lc="$(vivid generate gruvbox-dark-soft-nobg 2>/dev/null)"

  if [ -n "$_lc" ]; then
    export LS_COLORS="$_lc"
  fi

  unset _lc
fi

# --- prompt: oh-my-zsh robbyrussell ----------------------------------------
#   ➜  vdi-setup git:(main) ✗
# green arrow after success, red after failure; ✗ when the repo is dirty
_prompt() {
  local status=$? arrow git=""
  local c_reset='\[\e[0m\]' c_bold='\[\e[1m\]'
  local c_red='\[\e[31m\]' c_green='\[\e[32m\]' c_yellow='\[\e[33m\]'
  local c_blue='\[\e[34m\]' c_cyan='\[\e[36m\]'

  if [ "$status" -eq 0 ]; then
    arrow="${c_bold}${c_green}➜"
  else
    arrow="${c_bold}${c_red}➜"
  fi

  local branch
  branch="$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)"

  if [ -n "$branch" ]; then
    git="${c_blue}git:(${c_red}${branch}${c_blue})"

    if [ -n "$(git status --porcelain --ignore-submodules=dirty 2>/dev/null | head -n1)" ]; then
      git="$git ${c_yellow}✗"
    fi

    git=" $git"
  fi

  PS1="${arrow}  ${c_cyan}\W${git}${c_reset} "
}

PROMPT_COMMAND="_prompt${PROMPT_COMMAND:+; $PROMPT_COMMAND}"
