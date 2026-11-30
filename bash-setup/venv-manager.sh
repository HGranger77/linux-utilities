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
