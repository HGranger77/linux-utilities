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
# Looks for the interpreters directly, as "uv python list" is slow on WSL.
function _vc_versions() {
        COMPREPLY=()
        [[ $COMP_CWORD -eq 2 ]] || return 0
        local dirs dir python version seen=" "
        IFS=: read -ra dirs <<< "$PATH"
        for dir in "${dirs[@]}" "${UV_PYTHON_INSTALL_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/uv/python}"/*/bin; do
                # Directories shared from Windows are slow to read and have no Linux Python
                [[ $dir == /mnt/* || $dir == /usr/lib/wsl/* ]] && continue
                for python in "$dir"/python3.[0-9]*; do
                        version=${python##*/python}
                        [[ $version =~ ^3\.[0-9]+$ ]] || continue # skips python3.13-config etc.
                        if [[ -x $python && $version == "$2"* && $seen != *" $version "* ]]; then
                                seen+="$version "
                                COMPREPLY+=("$version")
                        fi
                done
        done
}
complete -F _vc_versions vc
