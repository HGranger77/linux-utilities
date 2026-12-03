# Loaded at the end of ~/.profile in bash login shells (make setup-shell).
# LINUX_UTILS_PATH is set in ~/.env.

. "$LINUX_UTILS_PATH/bash-setup/venv-manager.sh"

# Keep an already active venv, otherwise activate "base"
venv="${VIRTUAL_ENV:-$HOME/.virtualenvs/base}"
if [ -f "$venv/bin/activate" ]; then
    # ~/.profile loads ~/.bashrc, which may have activated the venv, then changes
    # PATH. Take the venv off PATH and activate it again, so it ends up first
    # without undoing those changes.
    PATH=":$PATH:"
    PATH="${PATH//":$venv/bin:"/:}"
    PATH="${PATH#:}"
    PATH="${PATH%:}"
    unset _OLD_VIRTUAL_PATH
    . "$venv/bin/activate"
fi
unset venv
