# dotfiles / rhel

My shell and tmux setup for Linux machines where I can't use zsh or a tiling
window manager (bash + tmux only). Neovim lives in its own repo:
[UShouldRun/Nvim-config](https://github.com/UShouldRun/Nvim-config).

| File | What it is |
|---|---|
| `.bashrc` | port of my `~/.zshrc`: PATH, aliases, oh-my-zsh git aliases, zoxide/vivid/bat if present, robbyrussell-style prompt |
| `.bash_profile` | login bash → `.bashrc` |
| `.inputrc` | zsh-like completion (case-insensitive, Tab cycles, prefix history search) |
| `.tmux.conf` | tmux as the window manager: windows = harpoon slots 1-9, panes = tiles, no plugins |
| `cshrc.append` | optional: appended to the end of `~/.cshrc`, hands interactive csh shells to bash |

## Setup

```sh
git clone https://github.com/UShouldRun/dotfiles ~/dotfiles
for f in .bashrc .bash_profile .inputrc .tmux.conf; do
  [ -e ~/$f ] && mv ~/$f ~/$f.bak
  ln -s ~/dotfiles/rhel/$f ~/$f
done
```

Getting bash without changing the login shell (csh stays the default):

- **Preferred:** the terminal profile runs a custom command
  `tcsh -c "exec tmux new-session -A -s main"`. csh reads `~/.cshrc` first,
  then tmux opens bash in every pane (`default-shell` in `.tmux.conf`).
- **Fallback:** `cat ~/dotfiles/rhel/cshrc.append >> ~/.cshrc`. Undo by deleting
  that block.

## tmux keys

Prefix is `C-s` (or the default `C-b`).

| Harpoon | | Tiling | |
|---|---|---|---|
| `1..9` | jump to slot | `Enter` / `v` | split right |
| `a` | move this window to slot N | `s` | split below |
| `e` | list windows and pick | `h j k l` | focus pane |
| `c` | new window | `H J K L` | resize (repeatable) |
| `,` | rename window | `f` | zoom pane |
| `r` | reload config | `Q` | close pane |
