# venv create: vc <name> [version]
# Uses uv (make setup-uv) with Python 3.13 unless another version is given.
function vc() {
        if [ $1 ]; then
                if declare -F deactivate > /dev/null; then
                        deactivate
                fi
                uv venv --seed --python ${2:-3.13} ~/.virtualenvs/$1 &&
                . ~/.virtualenvs/$1/bin/activate
        fi
}

# venv source: vs <name>
function vs() {
        if [ $1 ]; then
                . ~/.virtualenvs/$1/bin/activate
        fi
}

# venv list: vls
alias vls="ls ~/.virtualenvs/"

# venv remove: vrm <name>
function vrm() {
        # Only a single plain name, so nothing but one environment can be deleted
        if [[ $# -ne 1 || -z $1 || $1 == */* || $1 == . || $1 == .. ]]; then
                echo "Usage: vrm <name>" >&2
                return 1
        fi
        if [[ ! -d ~/.virtualenvs/$1 ]]; then
                echo "vrm: no environment named '$1'" >&2
                return 1
        fi
        rm -rf -- ~/.virtualenvs/"$1"
}

# Tab completion: environment names for vs and vrm
function _venv_names() {
        COMPREPLY=()
        [[ $COMP_CWORD -eq 1 ]] || return 0
        local dir
        for dir in ~/.virtualenvs/*/; do
                [[ -d $dir ]] || continue
                dir=${dir%/}
                dir=${dir##*/}
                if [[ $dir == "$2"* ]]; then
                        COMPREPLY+=("$dir")
                fi
        done
}
complete -F _venv_names vs vrm

# Tab completion: installed Python versions for the second argument of vc.
# The first argument is a new name, so nothing is suggested for it.
function _vc_versions() {
        COMPREPLY=()
        [[ $COMP_CWORD -eq 2 ]] || return 0
        local versions
        versions=$(uv python list --only-installed 2> /dev/null |
                sed -nE 's/^cpython-([0-9]+\.[0-9]+)\..*/\1/p' | sort -uV)
        COMPREPLY=($(compgen -W "$versions" -- "$2"))
}
complete -F _vc_versions vc
