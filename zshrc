EDITOR="fresh"
KUBE_EDITOR="$EDITOR"
GOPATH="$HOME/go"
PATH="$HOME/bin:$HOME/.cargo/bin:/usr/local/bin:/usr/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin:$GOPATH/bin"
MANPATH="/usr/local/man:$MANPATH"

PERL5LIB="/usr/local/perl5/lib/perl5${PERL5LIB:+:${PERL5LIB}}"; export PERL5LIB;
PERL_LOCAL_LIB_ROOT="/usr/local/perl5${PERL_LOCAL_LIB_ROOT:+:${PERL_LOCAL_LIB_ROOT}}"; export PERL_LOCAL_LIB_ROOT;
PERL_MB_OPT="--install_base \"/usr/local/perl5\""; export PERL_MB_OPT;
PERL_MM_OPT="INSTALL_BASE=/usr/local/perl5"; export PERL_MM_OPT;
TERM=xterm-256color

# The shellenv commands for homebrew are different
# based on mac and linux
if [[ "$OSTYPE" == "darwin"* ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# pyenv config
if type pyenv &>/dev/null; then
  export PYENV_ROOT="$HOME/.pyenv"
  export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init --path)"
  eval "$(pyenv virtualenv-init -)"
fi

if type direnv &>/dev/null; then
  eval "$(direnv hook zsh)"
fi

# Setup homebrew autocomplete
if type brew &>/dev/null; then
    FPATH=$(brew --prefix)/share/zsh/site-functions:$FPATH
fi

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# ssh
export SSH_KEY_PATH="~/.ssh/id_ecdsa_p384"
# Linux: use the systemd user ssh-agent so the key passphrase is asked once per boot
if [[ -z $SSH_AUTH_SOCK && -S $XDG_RUNTIME_DIR/openssh_agent ]]; then
  export SSH_AUTH_SOCK=$XDG_RUNTIME_DIR/openssh_agent
fi

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

alias bubu="brew update; brew outdated; brew upgrade -y"
alias py="python3"
alias piip="pip3"
alias java="java -cp ."
alias javac="javac -cp ."
alias kubectl="EDITOR=\"$EDITOR\" kubectl"
alias jj="JJ_EDITOR=\"$EDITOR\" jj"
alias zw="zed --wait"

# Keypad
# 0 . Enter
bindkey -s "^[Op" "0"
bindkey -s "^[On" "."
bindkey -s "^[OM" "^M"
# 1 2 3
bindkey -s "^[Oq" "1"
bindkey -s "^[Or" "2"
bindkey -s "^[Os" "3"
# 4 5 6
bindkey -s "^[Ot" "4"
bindkey -s "^[Ou" "5"
bindkey -s "^[Ov" "6"
# 7 8 9
bindkey -s "^[Ow" "7"
bindkey -s "^[Ox" "8"
bindkey -s "^[Oy" "9"
# + -  * /
bindkey -s "^[Ol" "+"
bindkey -s "^[Om" "-"
bindkey -s "^[Oj" "*"
bindkey -s "^[Oo" "/"

# vi mode
set -o vi
# vi mode binds Backspace and Ctrl-W to vi-* versions that won't delete text from before the
# point where insert mode was entered (e.g. after moving back in normal mode and pressing `i`).
# Rebind them to the regular commands so they can delete anything to the left of the cursor.
bindkey -M viins '^?' backward-delete-char
bindkey -M viins '^H' backward-delete-char
bindkey -M viins '^W' backward-kill-word

# Cursor shape and prompt character follow the vi mode:
# a block and '>' in normal mode (vicmd), a beam and ':' in insert mode.
# The escape codes are DECSCUSR: '\e[2 q' is a steady block, '\e[6 q' is a steady beam.
# The prompt character lives in psvar[1], which PROMPT reads through %1v, so the prompt
# can change without rebuilding PROMPT or turning on PROMPT_SUBST.
zle-keymap-select() {
  if [[ $KEYMAP == vicmd ]]; then
    print -n '\e[2 q'
    psvar[1]='>'
  else
    print -n '\e[6 q'
    psvar[1]=':'
  fi
  zle reset-prompt
}
# Every new prompt starts in insert mode, but zle-keymap-select doesn't fire for that, so set the beam
# and ':' here. Without this, a line accepted in normal mode would leave '>' on the next prompt.
zle-line-init() {
  print -n '\e[6 q'
  psvar[1]=':'
  zle reset-prompt
}
# Switch back to a block before a command runs, so programs that don't set their own cursor don't inherit the beam.
zle-line-finish() { print -n '\e[2 q' }
zle -N zle-keymap-select
zle -N zle-line-init
zle -N zle-line-finish

# Prompt: the full path with $HOME shown as ~ in bright green (color 10 is the bright variant of green).
# The trailing character replaces '%#', so the prompt no longer turns into '#' when running as root.
# %1v is ':' in insert mode and '>' in normal mode; zle-keymap-select above keeps it in step.
psvar[1]=':'
PROMPT='%F{10}%~%f%1v '

# Right prompt: last exit code, how long the last command ran, and the date and time the prompt was drawn.
# zsh/datetime provides $EPOCHREALTIME, a sub-second clock, so short commands don't all read as 0s.
zmodload zsh/datetime
_cmd_timer_start() { _cmd_start=$EPOCHREALTIME }
_cmd_timer_stop() {
  local took=''
  # preexec doesn't run when Enter is pressed on an empty line, so no start time means no command ran
  # and the duration is left out instead of repeating the previous command's.
  if [[ -n $_cmd_start ]]; then
    local -F secs=$(( EPOCHREALTIME - _cmd_start ))
    local -i whole=secs
    if (( secs < 60 )); then
      printf -v took '%.3fs' secs
    else
      printf -v took '%dm%02ds' $(( whole / 60 )) $(( whole % 60 ))
    fi
    unset _cmd_start
  fi
  # %? and %D{...} are expanded when the prompt is drawn, so they stay current without PROMPT_SUBST.
  # %(?.a.b) picks green when the last exit code is 0 and red otherwise.
  # The duration carries its own separator so an empty-line prompt doesn't show two in a row.
  RPROMPT="%(?.%F{green}.%F{red})%?%f | ${took:+$took | }%D{%Y-%m-%d %H:%M:%S}"
}
preexec_functions+=(_cmd_timer_start)
precmd_functions+=(_cmd_timer_stop)

precmd_functions+=(set_win_title)

fpath=($HOME/.nix-profile/share/zsh/site-functions $fpath)

# Nix
if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
    . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
    PATH=$PATH:/nix/var/nix/profiles/default/bin
fi
# End Nix

export PATH="$HOME/Executables/:$HOME/.local/bin:$PATH"

source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Up/Down arrows only show history entries that start with what's already typed
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
# Terminals send one of two codes for each arrow key, so bind both
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search
