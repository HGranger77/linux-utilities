# Loaded at the end of ~/.bashrc (make setup-shell), so it comes after bash
# completion and any other PATH changes. LINUX_UTILS_PATH is set in ~/.env.

. "$LINUX_UTILS_PATH/bash-setup/venv-manager.sh"
. "$LINUX_UTILS_PATH/bash-setup/aliases.sh"
. "$LINUX_UTILS_PATH/bash-setup/git-aliases.sh"

# On WSL, drop Windows folders (/mnt/...) from PATH, except those listed in
# WINDOWS_PATH_KEEP in ~/.env, separated by ":". Searching them makes Tab on
# command names slow. When WINDOWS_PATH_KEEP is not set, PATH is left as it is.
if [ -n "${WINDOWS_PATH_KEEP+set}" ]; then
    _lu_path=
    IFS=: read -ra _lu_dirs <<< "$PATH"
    for _lu_dir in "${_lu_dirs[@]}"; do
        if [[ $_lu_dir == /mnt/* && ":$WINDOWS_PATH_KEEP:" != *":$_lu_dir:"* ]]; then
            continue
        fi
        _lu_path+="${_lu_path:+:}$_lu_dir"
    done
    PATH=$_lu_path
    unset _lu_path _lu_dirs _lu_dir
fi

# Keep an already active venv, otherwise activate "base".
# This comes last so that nothing above is put ahead of the venv on PATH.
if [ -n "$VIRTUAL_ENV" ] && [ -f "$VIRTUAL_ENV/bin/activate" ]; then
    . "$VIRTUAL_ENV/bin/activate"
elif [ -f ~/.virtualenvs/base/bin/activate ]; then
    . ~/.virtualenvs/base/bin/activate
fi
