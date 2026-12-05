# linux-utilities

Bash aliases, virtual environment commands and tool installers for Ubuntu, used on Ubuntu 22.04 under WSL.

## Structure

```
.
├── Makefile                 # Shell setup and tool installers (make help)
├── bash-setup/
│   ├── bashrc.sh            # Loaded by ~/.bashrc: loads the scripts below, activates a venv
│   ├── profile.sh           # Loaded by ~/.profile: venv commands and activation for login shells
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

### 3. Set up your shell

```bash
make setup-shell
```

This saves the repository's path as `LINUX_UTILS_PATH` in `~/.env`, and adds a short loader to the end of `~/.bashrc` and `~/.profile`:

- `~/.bashrc` loads `bash-setup/bashrc.sh`: the venv commands, aliases and Git aliases, then activates an environment.
- `~/.profile` loads `bash-setup/profile.sh` in bash login shells: the venv commands, then activates the environment again so it comes first on `PATH`.

It is safe to run again: it skips anything already set up, and keeps an existing `LINUX_UTILS_PATH`. If you move the repository, update `~/.env`.

Keep the loader at the end of `~/.bashrc`, after bash completion and any other `PATH` changes.

### 4. Create the `base` environment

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
| `make setup-shell` | Sets `LINUX_UTILS_PATH` in `~/.env` and loads `bash-setup` from `~/.bashrc` and `~/.profile` |
| `make setup-uv` | Installs or updates uv with its official installer, which may edit your shell startup files |
| `make setup-eza` | Installs eza from its apt repository (uses `sudo`) |
| `make setup-fzf` | Installs or updates fzf in `~/.fzf` and enables it in `~/.bashrc` |
| `make setup-ffmpeg` | Installs your distribution's version of ffmpeg (uses `sudo`) |

With fzf, **Ctrl-R** searches command history, **Ctrl-T** picks a file, and `cd **` followed by **Tab** picks a directory. Run `source ~/.bashrc` or open a new terminal after installing it.

## Windows folders on PATH (WSL)

WSL adds your Windows `PATH` to Linux, and searching those folders makes Tab completion of command names slow. To keep only some of them, list the folders in `~/.env`, separated by `:`:

```bash
WINDOWS_PATH_KEEP="/mnt/c/Users/<you>/AppData/Local/Programs/Microsoft VS Code/bin:/mnt/c/Program Files/Docker/Docker/resources/bin"
```

New interactive shells then drop every other `/mnt/...` folder from `PATH`. Programs in dropped folders still run by their full path, such as `/mnt/c/WINDOWS/explorer.exe .`. Set it to `""` to drop them all, or remove the line to keep them all.

Copy folder names exactly as `echo "$PATH" | tr : '\n'` prints them, including any trailing `/`.

## Updating

The scripts load straight from your clone, so pull and reload:

```bash
git -C "$LINUX_UTILS_PATH" pull
source ~/.bashrc
```

Open a new terminal if an alias or command was removed, as reloading doesn't remove old ones.
