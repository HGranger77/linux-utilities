## Bash

alias be='vim ~/.bashrc'
alias bs='source ~/.bashrc'
alias c='clear'

## Files

# Use eza for ls when it is installed (make setup-eza)
if command -v eza > /dev/null; then
        alias ls='eza --icons --group-directories-first'
fi

## Python

alias py='python'
alias pyt='python3 -m pytest'

## Kubernetes

alias k='kubectl'
