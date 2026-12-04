# dotfiles / rhel

My shell and tmux setup for Linux machines where I can't use zsh or a tiling
window manager (bash + tmux only). Neovim lives in its own repo:
[UShouldRun/Nvim-config](https://github.com/UShouldRun/Nvim-config).

| File | What it is |
|---|---|
| `bashrc` | sourced from the machine's `~/.bashrc` (which stays untouched): port of my `~/.zshrc` with PATH, aliases, oh-my-zsh git aliases, zoxide/vivid/bat if present, robbyrussell-style prompt |
| `.inputrc` | zsh-like completion (case-insensitive, Tab cycles, prefix history search) |
| `.tmux.conf` | tmux as the window manager: windows = harpoon slots 1-9, panes = tiles, no plugins |
| `.Xresources` | xterm like my Alacritty (colours, font), and sends Ctrl+1..8 to nvim; `xrdb -merge ~/.Xresources` |
| `cshrc.append` | optional: appended to the end of `~/.cshrc`, hands interactive csh shells to bash |

## Setup

```sh
git clone https://github.com/UShouldRun/dotfiles ~/dotfiles
```

Add this one line at the end of `~/.bashrc` (don't replace the file):

```sh
[ -f ~/dotfiles/rhel/bashrc ] && . ~/dotfiles/rhel/bashrc
```

Link the files that are only mine:

```sh
for f in .inputrc .tmux.conf .Xresources; do
  [ -e ~/$f ] && mv ~/$f ~/$f.bak
  ln -s ~/dotfiles/rhel/$f ~/$f
done
```

`git pull` in `~/dotfiles` updates everything; nothing needs copying again.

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
