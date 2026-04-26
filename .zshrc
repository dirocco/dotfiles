#zmodload zsh/zprof

PROMPT=$'%{\e[1;36m%}%# %{\e[0m%}'
RPROMPT=$'%{\e[1;36m%}%~ %{\e[0m%}'

#home
bindkey '\e[H' beginning-of-line

#end
bindkey '\e[F' end-of-line

#delete
bindkey '\e[3~' delete-char

alias l="ls -F"
alias ls="ls -F"
alias ll="ls -l"
alias s="ssh -Y"
alias bc="bc -l"
alias vi="vim -p"
alias open='xdg-open'
alias m='make -j10'

function open() { command xdg-open "$@" &> /dev/null &; }

alias cpustatus='cat /proc/cpuinfo | grep MHz && sensors'

# Shell functions
setenv() { export $1=$2 } # csh compatibility

setopt SHARE_HISTORY           # Share history across all sessions
setopt HIST_IGNORE_DUPS        # Don't record duplicate entries
setopt HIST_IGNORE_ALL_DUPS    # Remove older duplicate if new one added
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.history

#eval $(ssh-agent)

export PATH="$HOME/local/bin:$HOME/.local/bin:$PATH"

export EDITOR=/usr/bin/vim
bindkey -e

alias batterystats='upower -i /org/freedesktop/UPower/devices/battery_BAT1'

alias tleft='tmux new-session -AD -s left'
alias tright='tmux new-session -AD -s right'

alias initctags='ctags -R --c++-kinds=+p --fields=+iaS --extra=+q /usr/include'

#alias gdb="/opt/gdb-12.1/bin/gdb"
#alias oldgdb='~/code/os/gdb-7.6.1/gdb/gdb'

alias nmake='reset; tmux clear-history; time make -j`nproc`'

cd ~/code

# qwen cli auth stuff
export OPENAI_API_KEY="none"
export LOCAL_API_KEY="none"
export OPENAI_BASE_URL="http://localhost:8181/v1"
export OPENAI_MODEL="local-qwen"

#zprof

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
