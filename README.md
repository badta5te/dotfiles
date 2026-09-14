# dotfiles

Restored on a new Mac via [`mise bootstrap`](https://mise.jdx.dev/bootstrap.html):
this repo is cloned to `~/dotfiles` and mirrors `$HOME`, so `~/.zshrc`,
`~/.config/nvim`, etc. end up as symlinks back into the repo. Everything is
declared in [`.config/mise/config.toml`](.config/mise/config.toml).

## Fresh machine setup

1. Xcode Command Line Tools: `xcode-select --install`
2. Homebrew: https://brew.sh
3. Clone this repo:
   ```
   git clone git@github.com:badta5te/dotfiles.git ~/dotfiles
   ```
4. Install everything in `Brewfile` (formulae, casks), mise included:
   ```
   cd ~/dotfiles && brew bundle install
   ```
5. Clone oh-my-zsh and its plugins, symlink the dotfiles and install the
   languages. Run it from `~/dotfiles`: the global mise config is not linked
   yet, so mise picks up `.config/mise/config.toml` from the repo:
   ```
   cd ~/dotfiles && mise bootstrap --yes
   ```
6. Open a new terminal (picks up `.zshrc`) and `nvim` (Lazy will sync
   plugins on first launch).
7. Check what is still missing — logins and system permissions:
   ```
   mise doctor project
   ```

## Manual steps (can't be scripted)

`mise doctor project` checks these and prints a hint for each failure:

- **Karabiner-Elements**: grant Input Monitoring / Accessibility in System
  Settings, then it picks up `~/.config/karabiner/karabiner.json` on its own.
- **1Password**: sign in and turn on the SSH agent; `op` CLI auth follows from
  the desktop app, commits are signed with `op-ssh-sign`.
- Sign in to whatever else needs it: GitHub CLI (`gh auth login`), Heroku, etc.

## What lives where

- **Homebrew** (`Brewfile`) — apps, casks and standalone CLI tools.
- **mise** (`.config/mise/config.toml`):
  - `[tools]` — language runtimes and anything installed *through* a language:
    `gem:`, `npm:`, `go:`.
  - `[bootstrap.repos]` — oh-my-zsh, its theme and plugins.
  - `[dotfiles]` — symlinks into `$HOME`. An entry without `source` points to
    the same path under `~/dotfiles` (`dotfiles.root`).
  - `[doctor.checks.*]` — probes for the logins and permissions above.

## Shell

`~/.zshrc` is a plain file with a single line that sources
[`.config/zsh/rc.zsh`](.config/zsh/rc.zsh), where the whole config lives.
Installers that append to `~/.zshrc` (OrbStack, bun, …) end up there instead of
in the repo — move what is worth keeping into `rc.zsh`.

`~/.zprofile` gets the same treatment: mise only makes sure it starts with
`brew shellenv`, the rest is whatever installers put there.

Ctrl-R is [atuin](https://github.com/atuinsh/atuin) (local history database, no
sync login); Up arrow is still plain zsh history. After restoring on a new
machine, pull the old history in with `atuin import zsh`. `git diff` and
lazygit render through [delta](https://github.com/dandavison/delta).

Machine-local exports and tokens go into `~/.config/zsh/local.zsh`, git
overrides into `~/.gitconfig.local`. Neither is tracked.

oh-my-zsh doesn't update itself (`zstyle ':omz:update' mode disabled`):
the clone and its plugins are updated with `mise bootstrap repos update`.

## Commit signing

Commits are signed with ssh keys (`gpg.format = ssh`):

- by hand — the 1Password key through `op-ssh-sign`;
- from Claude Code — `~/.ssh/claude_signing` with plain `ssh-keygen`, set by
  the `GIT_CONFIG_*` env in `~/.claude/settings.json`.

Both public keys are in [`.config/git/allowed_signers`](.config/git/allowed_signers),
so `git log --show-signature` verifies them locally. Each has to be added to
GitHub as a *signing* key.

## Commands

```
mise bootstrap --dry-run      # see what would change
mise bootstrap status         # state of repos, dotfiles and tools
mise bootstrap repos update   # pull oh-my-zsh and the plugins
mise doctor project           # check logins and permissions
```

To track a new dotfile: move it into the same path under `~/dotfiles`, add an
entry to `[dotfiles]` and run `mise bootstrap dotfiles apply`.

## Updating the Brewfile snapshot

After installing/removing packages, refresh the tracked list with:
```
cd ~/dotfiles && brew bundle dump --force --no-vscode --no-describe --no-go --no-cargo
```
