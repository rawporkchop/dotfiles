export PATH="$HOME/.local/bin:$PATH"

source ~/.config/zsh/neovide.zsh
source "/opt/homebrew/opt/fuzzycd/bin/fuzzycd"

# source ~/Plugins/zshrinkwrap/zshrinkwrap.plugin.zsh

notes() {
  local SESSION="${1:-edu}"   # default to "edu" if no arg given
  local DIR="$HOME/Notes/$SESSION"

  if [ -n "$TMUX" ]; then
    # Already inside tmux
    if tmux has-session -t "$SESSION" 2>/dev/null; then
      tmux switch-client -t "$SESSION"
    else
      tmux new-session -d -s "$SESSION" -c "$DIR"
      tmux switch-client -t "$SESSION"
    fi
  else
    # Not in tmux
    if tmux has-session -t "$SESSION" 2>/dev/null; then
      tmux attach -t "$SESSION"
    else
      tmux new -s "$SESSION" -c "$DIR"
    fi
  fi
}

defaultnote() {
  local DIR="${1:-./MyNotes}"
  echo "Copying default note template to $DIR"
  cp -r ~/Notes/config/default/ "$DIR"
}

alias vim='nvim'
alias py='cd "$HOME/Documents/Projects/Python/"'
alias edudir='cd ~/Notes/edu/freshman/Spring/'
alias olab='ssh olarsson@openlab.ics.uci.edu'
alias tach='tmux attach -t'
alias tnew='tmux new -t'

alias tonk='open ~/Dev/ToneKernel/build/ToneKernel_artefacts/Debug/Standalone/ToneKernel.app'

export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"
export PATH="$HOME/.local/share/nvim/mason/bin:$PATH"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"

source $HOME/.zshplugins/zsh-autocomplete/zsh-autocomplete.plugin.zsh
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="/opt/homebrew/opt/llvm/bin:$PATH"

# Added by LM Studio CLI (lms)
export PATH="$PATH:$HOME/.lmstudio/bin"
# End of LM Studio CLI section

eval "$(fnm env --use-on-cd --shell zsh)"

export NVM_DIR="$HOME/.nvm"
  [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm
  [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"  # This loads nvm bash_completio
