# Loaded at the end of ~/.bashrc (make setup-shell), so it comes after bash
# completion and any other PATH changes. LINUX_UTILS_PATH is set in ~/.env.

. "$LINUX_UTILS_PATH/bash-setup/venv-manager.sh"
. "$LINUX_UTILS_PATH/bash-setup/aliases.sh"
. "$LINUX_UTILS_PATH/bash-setup/git-aliases.sh"

# Keep an already active venv, otherwise activate "base".
# This comes last so that nothing above is put ahead of the venv on PATH.
if [ -n "$VIRTUAL_ENV" ] && [ -f "$VIRTUAL_ENV/bin/activate" ]; then
    . "$VIRTUAL_ENV/bin/activate"
elif [ -f ~/.virtualenvs/base/bin/activate ]; then
    . ~/.virtualenvs/base/bin/activate
fi
