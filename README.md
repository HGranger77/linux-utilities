# linux-utilities

Bash aliases, virtual environment commands and tool installers for Ubuntu, used on Ubuntu 22.04 under WSL.

## Structure

```
.
├── Makefile                 # Tool installers (make help)
├── bash-setup/
│   ├── aliases.sh           # General aliases
│   ├── git-aliases.sh       # Git aliases with tab completion
│   ├── venv-manager.sh      # vc, vs, vls, vrm with tab completion
│   ├── fuzzy-find.sh        # Loads fzf (make setup-fzf already does this)
│   ├── ps1.sh               # Optional prompt
│   └── compare.sh           # Placeholder, no code yet
└── vscode-extensions.txt    # Short names of VS Code extensions, for reference
```

## Setup

You need `git`, `make`, `wget` and `sudo` access.

### 1. Clone the repository

```bash
git clone git@github.com:HGranger77/linux-utilities.git
cd linux-utilities
```

### 2. Install the tools

```bash
make setup-uv      # needed by vc
make setup-eza     # used by ls
make setup-fzf     # fuzzy search
make setup-ffmpeg
```

### 3. Tell your shell where the repository is

From the repository folder, add its path to `~/.env`:

```bash
echo "LINUX_UTILS_PATH=\"$PWD\"" >> ~/.env
```

### 4. Load the scripts from `~/.bashrc`

Add this at the end of `~/.bashrc`. It must come after bash completion is loaded (the Ubuntu default file already does that) and after any other `PATH` changes.

<!-- bashrc -->
```bash
# Load local paths, then the venv commands and aliases from linux-utilities
[ -f ~/.env ] && . ~/.env
if [ -d "$LINUX_UTILS_PATH/bash-setup" ]; then
    . "$LINUX_UTILS_PATH/bash-setup/venv-manager.sh"
    . "$LINUX_UTILS_PATH/bash-setup/aliases.sh"
    . "$LINUX_UTILS_PATH/bash-setup/git-aliases.sh"
fi

# Keep an already active venv, otherwise activate "base".
# This stays last so that nothing above is put ahead of the venv on PATH.
if [ -n "$VIRTUAL_ENV" ] && [ -f "$VIRTUAL_ENV/bin/activate" ]; then
    . "$VIRTUAL_ENV/bin/activate"
elif [ -f ~/.virtualenvs/base/bin/activate ]; then
    . ~/.virtualenvs/base/bin/activate
fi
```

### 5. Do the same for login shells in `~/.profile`

`~/.profile` changes `PATH` after it loads `~/.bashrc`, which can put other programs ahead of the active environment. Add this at the end of `~/.profile`:

<!-- profile -->
```bash
# Load local paths, the venv commands and a venv, as ~/.bashrc does (bash only)
if [ -n "$BASH_VERSION" ]; then
    [ -f ~/.env ] && . ~/.env
    if [ -f "$LINUX_UTILS_PATH/bash-setup/venv-manager.sh" ]; then
        . "$LINUX_UTILS_PATH/bash-setup/venv-manager.sh"
    fi

    # Keep an already active venv, otherwise activate "base"
    venv="${VIRTUAL_ENV:-$HOME/.virtualenvs/base}"
    if [ -f "$venv/bin/activate" ]; then
        # ~/.bashrc may have activated it before the PATH changes above. Take it
        # off PATH and activate it again, so it ends up first without undoing them.
        PATH=":$PATH:"
        PATH="${PATH//":$venv/bin:"/:}"
        PATH="${PATH#:}"
        PATH="${PATH%:}"
        unset _OLD_VIRTUAL_PATH
        . "$venv/bin/activate"
    fi
    unset venv
fi
```

### 6. Create the `base` environment

Open a new terminal, then run:

```bash
vc base
```

New shells now activate `base` automatically.

## Virtual environments

Environments are stored in `~/.virtualenvs/`.

| Command | Does | Tab completes |
|---|---|---|
| `vc <name> [version]` | Creates and activates an environment with `pip`, using Python 3.13 unless you give a version | Installed Python versions |
| `vs <name>` | Activates an environment | Environment names |
| `vls` | Lists environments | |
| `vrm <name>` | Removes one environment | Environment names |

```bash
vc myproject          # Python 3.13
vc legacy 3.10        # another version
vs base               # switch back
vrm legacy
```

- uv downloads a requested Python version if it isn't installed, unless Python downloads are disabled.
- `vc` gives an error if the name is already in use. Use `vs` to activate it.

## Aliases

### General (`aliases.sh`)

| Alias | Runs |
|---|---|
| `be` | `vim ~/.bashrc` |
| `bs` | `source ~/.bashrc` |
| `c` | `clear` |
| `ls` | `eza --icons --group-directories-first`, if eza is installed |
| `py` | `python` |
| `pyt` | `python3 -m pytest` (needs pytest in the active environment) |
| `k` | `kubectl` (not installed by this repository) |

`ls -lt` and `ls -ltr` fail with eza. Use `\ls -ltr` for the standard `ls`. The icons need a [Nerd Font](https://www.nerdfonts.com/) in your terminal.

### Git (`git-aliases.sh`)

Each alias has the tab completion of the Git command it runs.

| Alias | Runs |
|---|---|
| `ga` | `git add` |
| `gb` | `git branch` |
| `gc` | `git commit -m` |
| `gch` | `git checkout` |
| `gf` | `git fetch; git pull` (arguments go to `git pull`) |
| `gp` | `git push` |
| `gpl` | `git pull` |
| `gs` | `git status` |

## Tool installers

Run `make help` to list all targets. The `build`, `clean` and `test` targets are placeholders.

| Target | Does |
|---|---|
| `make setup-uv` | Installs or updates uv with its official installer, which may edit your shell startup files |
| `make setup-eza` | Installs eza from its apt repository (uses `sudo`) |
| `make setup-fzf` | Installs or updates fzf in `~/.fzf` and enables it in `~/.bashrc` |
| `make setup-ffmpeg` | Installs your distribution's version of ffmpeg (uses `sudo`) |

With fzf, **Ctrl-R** searches command history, **Ctrl-T** picks a file, and `cd **` followed by **Tab** picks a directory. Run `source ~/.bashrc` or open a new terminal after installing it.

## Updating

The scripts load straight from your clone, so pull and reload:

```bash
git -C "$LINUX_UTILS_PATH" pull
source ~/.bashrc
```

Open a new terminal if an alias or command was removed, as reloading doesn't remove old ones.
