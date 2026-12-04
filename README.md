# dotfiles

My macOS configs, managed with [GNU Stow](https://www.gnu.org/software/stow/).

Each top-level folder is a Stow package whose contents mirror `$HOME`:

| Package     | Links to                                   |
|-------------|--------------------------------------------|
| `zsh`       | `~/.zshrc`, `~/.zprofile`, `~/.config/zsh` |
| `nvim`      | `~/.config/nvim`                           |
| `tmux`      | `~/.tmux.conf`                             |
| `aerospace` | `~/.aerospace.toml`                        |
| `git`       | `~/.gitconfig`, `~/.gitignore_global`, `~/.config/git` |
| `karabiner` | `~/.config/karabiner`                      |
| `alacritty` | `~/.config/alacritty`                      |
| `kitty`     | `~/.config/kitty`                          |

`Brewfile` lists everything installed with Homebrew.

## New machine

```sh
git clone https://github.com/rawporkchop/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

## Day to day

The files in `$HOME` are symlinks into this repo, so edit them in place and commit here.

```sh
stow -t ~ <package>          # link a package
stow -D -t ~ <package>       # unlink it
stow -R -t ~ <package>       # relink after adding/removing files
brew bundle dump --force     # refresh the Brewfile (run in this folder)
```

To add a new tool, mirror its path under a new package folder, e.g.
`lazygit/.config/lazygit/config.yml`, then `stow -t ~ lazygit`.
