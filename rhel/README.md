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
| `clearcase.sh` | sourced by `bashrc`: `clearcase SUB` runs the cc* / cleartool commands, `clearcase help` lists them |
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

## ClearCase

`clearcase` on its own (or `clearcase help`) lists every subcommand, grouped
like `tmux-help`; Tab completes them. Arguments go through to the real
command: `clearcase checkout f.c`, `clearcase scope ER TH`, `clearcase make
raw_debug`, `clearcase deliver -o`. `ccd` is left as it is.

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

## GNOME shortcuts (Ctrl+Alt: Windows, GlazeWM and Citrix leave it alone)

Per-user settings, run once on a new machine:

```sh
# Ctrl+Alt+Space: search apps; Enter switches to it if open, else launches
gsettings set org.gnome.shell.keybindings toggle-overview "['<Control><Alt>space']"
# Ctrl+Alt+1..9: favourite N (focus, or launch if not open)
for i in 1 2 3 4 5 6 7 8 9; do gsettings set org.gnome.shell.keybindings switch-to-application-$i "['<Control><Alt>$i']"; done
# window keys, i3-style
gsettings set org.gnome.desktop.wm.keybindings toggle-maximized "['<Control><Alt>f']"
gsettings set org.gnome.desktop.wm.keybindings switch-windows "['<Control><Alt>j']"
gsettings set org.gnome.desktop.wm.keybindings switch-windows-backward "['<Control><Alt>k']"
gsettings set org.gnome.desktop.wm.keybindings close "['<Control><Alt>q']"
gsettings set org.gnome.desktop.interface enable-animations false
```

Favourites order = number order: Activities, right-click an app, Add to
Favourites. Check with `gsettings get org.gnome.shell favorite-apps`.
Undo a key with `gsettings reset <schema> <key>`.

## Firefox (my Zen settings, no bookmarks)

`firefox/user.js`: vertical tabs (collapsed, expand on hover), dark theme,
bookmarks bar, new-tab page without news/sponsored, speed and no telemetry.
`firefox/chrome/`: the new-tab wallpaper (`userContent.css` + `wallpaper.png`).
Vertical tabs need Firefox 136+ (`about:support`).

1. In Firefox open `about:profiles`, note the profile's **Root Directory**, then quit Firefox.
2. Link both into it (if the profile already has a `chrome` folder, link the two files inside it instead):
   ```sh
   ln -s ~/dotfiles/rhel/firefox/user.js <Root Directory>/user.js
   ln -s ~/dotfiles/rhel/firefox/chrome  <Root Directory>/chrome
   ```
3. Start Firefox and open a new tab.
