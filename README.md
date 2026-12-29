# dotfiles

This _dotfiles_ repository provides the setup for Arch Linux and Mac.

## Overview

![](./image/top-image.png)

### Environment

| heading           | description                                     |
| ----------------- | ----------------------------------------------- |
| OS                | [Omarchy(Arch Linux)](https://omarchy.org), Mac |
| shell             | zsh, bash                                       |
| package manager   | brew, pacman,yay                                |
| dotfiles manager  | GNU Stow                                        |
| terminal emulator | kitty, ghostty                                  |
| editor            | NeoVim, Vim                                     |

### Dotfiles structure

```bash
.
├── LICENSE
├── README.md
├── doc
│   ├── FAQ.md
│   └── pacman-usage.md
├── image
├── install-packages.txt # install packages list
├── home-config # for symlink based on $HOME
├── root-config # for symlink based on /
├── templates # project templates to copy (not symlinked)
└── scripts
    ├── add-symlink.sh # symlink install script
    ├── apply-template.sh # copy a template into a project
    └── install-package.sh # package install script

22 directories, 14 files
```

## Installation

### General

1. Download

```bash
git clone https://github.com/RyoK73/dotfiles.git
cd dotfiles
```

2. Install packages.

- Arch Linux(`pacman`): Run `./install-package/omarchy-setup.sh`
- Mac(`brew`): Run `./install-package/mac-setup.sh`

3. Add symlinks

- To `$HOME/`:
  ```bash
  cd ./home-config
  stow --adopt *
  git restore .
  ```
- To `/`(need Administrator Permission):
  ```bash
  cd ./root-config
  stow --adopt *
  git restore .
  ```

## Project templates

`templates/` has the config files that you copy into each project (e.g. Vitest config, Go `Makefile`).
Use `scripts/apply-template.sh` to copy them.

```bash
# List the available templates.
./scripts/apply-template.sh

# Copy a template into a project. Existing files are skipped.
./scripts/apply-template.sh node/vitest ~/dev/myapp
```

See [templates/README.md](./templates/README.md) for details.

## Prettier hook for Claude Code

Claude Code formats every file it changes with `Edit` or `Write`, but only in projects that have a Prettier config.
A config is a `.prettierrc*` file, a `prettier.config.*` file, or a `prettier` key in `package.json`.

The hook picks the first match in this table, so the version follows the project:

| Project setup                                   | Prettier used                   |
| ----------------------------------------------- | ------------------------------- |
| `package.json` lists `prettier` as a dependency | The copy in `node_modules`      |
| A project mise config lists Prettier            | The copy that mise installed    |
| Neither                                         | The one on `PATH`, outside mise |

The hook skips the file when the matching copy is not installed.

To pin a version in a project without `package.json`, run this in the project and add a Prettier config:

```bash
mise use npm:prettier@3.8.1
```

**Warning:** the hook runs without a permission prompt.
It executes the project's `node_modules` Prettier, JavaScript config, and plugins.
Be careful when Claude Code edits a repository you do not trust.

To test the hook, run `bash home-config/claude/.claude/hooks/prettier-format.test.sh`.

## Hyprland

The Hyprland config is written in Lua.
The personal files are in `home-config/hyprland/.config/hypr/`.
They load after the Omarchy defaults, so they only hold the overrides.

The config does not pin workspaces to monitors.
It uses the per-monitor workspaces that Omarchy provides, so there is no per-machine file in this repository.

### Disable the touchpad on a laptop

The touchpad setting depends on the machine, so this repository does not manage it.
Run the following command once on the machine:

```bash
omarchy-toggle-input-device touchpad off
```

- The device name is saved to `~/.local/state/omarchy/toggles/hypr/touchpad-disabled-name`.
  The touchpad stays disabled after `hyprctl reload` and after a reboot, because Omarchy reads that file when it loads the config.
- Run `omarchy-toggle-input-device touchpad on` to enable it again.
  `toggle` switches between the two states.
- The file is not part of this repository, so run the command again on a new machine.
- The previous `hosts/omarchy-note.conf` disabled the device `ftcs1000:00-2808:0101-touchpad`.
  Run `hyprctl devices` to see the touchpad name on another machine.

## Utility aliases and functions

- `sysup`: Update `zinit` and `pacman`.
- `dcd`: Change directory to the `dotfiles` repository , resolved from the `~/.zshrc` symlink path.

## Usage for GNU Stow

### Basic concept

GNU Stow symlinks the contents of a package directory into a target directory (`$HOME`).
The directory structure inside a package mirrors the structure it will create under `$HOME`.
Default target directory is `$HOME`(specified by `.stowrc`). So if you don't run it with `-t {target-directory}`, each file will be copied into `$HOME`.

### Usage in case

**Example: Create NeoVim symbolic link**

In my case,this is the file tree on `~/.config/nvim`

```bash
.
├── LICENSE
├── README.md
├── after
│   └── ftplugin
│       └── gitcommit.lua
├── init.lua
├── lazy-lock.json
├── lazyvim.json
├── lua
│   ├── config
│   │   ├── autocmds.lua
│   │   ├── keymaps.lua
│   │   ├── lazy.lua
│   │   └── options.lua
│   └── plugins
│       ├── autolist.lua
│       ├── autosave.lua
│       ├── bufferline.lua
│       ├── colorscheme.lua
│       ├── conform.lua
│       ├── example.lua
│       ├── lint.lua
│       ├── lsp.lua
│       ├── nvim-ts-autotag.lua
│       ├── operate.lua
│       ├── render-markdown.lua
│       ├── snacks.lua
│       └── suggestion.lua
└── stylua.toml
```

#### Add new file to dotfiles

Move the existing file (or directory) into the package directory, keeping the same relative path from `$HOME`, then run `stow` to symlink it back.

1. Create directory based on `$HOME`

```bash
cd {your-dotfiles-path}
mkdir -p ./home-config/nvim/.config
```

> `mkdir -p {management-directory}/{path-from-$HOME}`

2. Copy existing files

```bash
cp -r ~/.config/nvim ./home-config/nvim/.config/
```

#### Add symbolic link

**If the target files already exist on target directory, use `stow --adopt`.**

If the package directory already exists in the repository but hasn't been symlinked yet (e.g. after a fresh `git clone`), just run `stow` for it.

**If you copied existing files, commit the changes before running `stow`.**

```bash
stow -d ./home-config nvim
```

> `stow -d {parent directory of target} {target}`

#### Overwrite existing files with your dotfiles

When setting up a fresh environment (e.g. after reinstalling Linux), the target may already contain default files generated by a newly installed tool.
Since plain `stow` fails on conflicting files, use `--adopt` to pull them into the repository, then discard that change with `git checkout` so your dotfiles win.

```bash
stow --adopt -d ./home-config nvim
git checkout -- .
```

> `--adopt` temporarily overwrites the repository with the existing file's content so stow can create the symlink;
> `git checkout -- .` immediately reverts that content back to your tracked dotfiles.

#### Delete existing symbolic link

Pass `-D` to `stow` to remove the symlinks for a package without deleting the files in the repository.

```bash
stow -D -d ./home-config nvim
```

#### Show list of existing symbolic link

`stow` has no built-in listing command, so use `find` to list symlinks under `$HOME` that point into this repository.

```bash
find ~ -type l -lname '*dotfiles*'
```

## Resister SSH-Key

If you use SSH-Key to signature your git commit, use `keychain` and setup the following to skip password input for each commit.

1. Generate SSH-Key

```bash
ssh-keygen -t ed25519 -C "user_name@device_name" -f ~/.ssh/id_ed25519_user_name
```

2. Install `keychain`

```bash
sudo pacman -S keychain
```

3. Change a keychain command in `.zshrc`.

```bash
eval "$(keychain --eval --quiet your-ssh-filename)"
```

4. Restart Shell

## License

MIT
