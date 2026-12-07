[[ $- == *i* ]] || return
_have() { command -v "$1" >/dev/null 2>&1; }
_path_add() { [[ -d $1 && ":$PATH:" != *":$1:"* ]] && PATH="$1:$PATH"; }

_gp() {
  local b
  b=$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null) || return
  printf ':\001\033[33m\002%s\001\033[00m\002' "$b"
}
PS1='\[\e[34m\]\w\[\e[0m\]$(_gp)\$ '

shopt -s histappend checkwinsize
HISTCONTROL=ignoreboth:erasedups
HISTSIZE=100000 HISTFILESIZE=100000

# set -o vi
# for s in 'keyseq-timeout 10' 'show-mode-in-prompt on' 'vi-ins-mode-string \1\e[6 q\2' 'vi-cmd-mode-string \1\e[2 q\2'; do bind "set $s"; done
# for k in l:clear-screen a:beginning-of-line e:end-of-line; do bind -m vi-insert "\"\\C-${k%%:*}\": ${k#*:}"; done

export EDITOR=nvim VISUAL=nvim LANG=en_US.UTF-8 GOPATH=$HOME/.go CLIPBOARD_NOGUI=1 GIT_COMPLETION_SHOW_ALL_COMMANDS=1
export GPG_TTY=${GPG_TTY:-$(tty)}
export KUBECONFIG=$HOME/.kube/config:$HOME/Documents/mine/homelab/talos-k8s/generated/kubeconfig
export TALOSCONFIG=$HOME/Documents/mine/homelab/talos-k8s/generated/talosconfig

for d in "$HOME/.local/bin" "$HOME/.config/scripts" "$HOME/.cargo/bin" \
         "$HOME/.go/bin" "$HOME/.orbstack/bin"; do _path_add "$d"; done

if [[ $OSTYPE == darwin* ]]; then
  [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
  for f in "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh" \
           /Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash; do
    [[ -r $f ]] && . "$f"
  done
  _path_add /Applications/Postgres.app/Contents/Versions/latest/bin
  _path_add /Library/Frameworks/Python.framework/Versions/3.12/bin
else
  shopt -oq posix || . /usr/share/bash-completion/bash_completion 2>/dev/null \
                  || . /etc/bash_completion 2>/dev/null
fi

if ls --color=auto / >/dev/null 2>&1; then alias ls='ls -h --color=auto'; else alias ls='ls -hG'; fi
alias ll='ls -halF' grep='grep --color=auto' \
      k9s='TERM=xterm-256color k9s' \
      brew-dump='brew bundle dump --file=~/.config/homebrew/Brewfile --force'

_have zoxide && eval "$(zoxide init bash)"
_have fzf    && eval "$(fzf --bash)"
_have atuin  && eval "$(atuin init bash --disable-up-arrow --disable-ai)"
