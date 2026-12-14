# dotfiles

personal setups and other things

# folders

- git - git configuration (`.gitconfig`, `.gitignore_global`)
- hammerspoon - contains automation scripts
- idea - JetBrains IDE properties/vmoptions
- scripts - contains various bash/zsh scripts
- windows - window specific dot files
- unix - configuration for zsh and other programs
  - .config
    - starship - shell prompt
    - kitty - terminal
    - karabiner - keybinding (for mac)
    - zed - editor settings
    - mise - runtime versions (node, java, pnpm, yarn)
    - gh - GitHub CLI settings (`hosts.yml` holds the auth token and is ignored)
    - btop - resource monitor
    - herdr - agent multiplexer

# Installation

0. Prereq
- Xcode Command Line Tools and Homebrew

```
xcode-select --install
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
```

1. Clone the repo (copy your SSH key over or add a new one to GitHub first)

```
git clone git@github.com:hbish/dotfiles.git ~/.dotfiles
```

2. Install Brewfile

```
brew bundle --file ~/.dotfiles/Brewfile
```

3. Symlink with stow (move aside any default files it reports as conflicts).
   Create `~/.config` first, otherwise stow links the whole `~/.config` into this repo.

```
mkdir -p ~/.config
cd ~/.dotfiles
stow unix git
```

4. Runtimes

```
mise install
```

5. Hammerspoon

Set up the `~/.hammerspoon` directory (note, hammerspoon configs can not be a symlink).

```
cp -R ~/.dotfiles/hammerspoon ~/.hammerspoon
```

Enable `Privacy & Security > Accessibility` access for Hammerspoon, Karabiner-Elements and AltTab.

6. macOS settings (run after the Brewfile, then log out and back in)

```
~/.dotfiles/scripts/macos-defaults.sh
```

# Not in the Brewfile

Install by hand: Spark Desktop, Spring, Vowen, Recordly, Guidejar, Antigravity IDE,
IntelliJ IDEA and DataGrip (via JetBrains Toolbox).
Fonts: copy `~/Library/Fonts` from the old machine (includes Pragmasevka Nerd Font, used by kitty).
Microsoft 365, Defender, Company Portal and PaperCut come from work device enrolment.
