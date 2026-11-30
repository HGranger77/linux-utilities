# Git aliases, with the same tab completion as the commands they run.
# Source this after bash completion has been loaded.

alias ga='git add'
alias gb='git branch'
alias gc='git commit -m'
alias gch='git checkout'
alias gf='git fetch; git pull'
alias gp='git push'
alias gpl='git pull'
alias gs='git status'

# __git_complete comes from git's completion script, which is otherwise only
# loaded the first time git itself is completed
if ! declare -F __git_complete > /dev/null && [ -f /usr/share/bash-completion/completions/git ]; then
        . /usr/share/bash-completion/completions/git
fi

if declare -F __git_complete > /dev/null; then
        # After a remote, git picks branch suggestions by reading the command name,
        # so give it "push" or "pull" in place of the alias
        function _git_alias_push() { words[__git_cmd_idx]=push; _git_push; }
        function _git_alias_pull() { words[__git_cmd_idx]=pull; _git_pull; }

        __git_complete ga _git_add
        __git_complete gb _git_branch
        __git_complete gc _git_commit
        __git_complete gch _git_checkout
        __git_complete gf _git_alias_pull # arguments go to the final "git pull"
        __git_complete gp _git_alias_push
        __git_complete gpl _git_alias_pull
        __git_complete gs _git_status
fi
