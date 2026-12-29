# Flavio’s dotfiles

## Test locally on Ubuntu x86_64 or WSL2

Run as your own user from the existing checkout. On minimal Ubuntu install
git, curl and ca-certificates with apt first.

```bash
bash ~/.config/setup.sh
bash ~/.config/setup.sh check
```

After testing, review the changes and publish when ready.

```bash
cd ~/.config
git status -sb
git add Brewfile README.md setup.sh fish/config.fish ghostty/config
git add nvim/setup-tools.lua nvim/lua/config/{lazy,options}.lua
git diff --cached
git commit -m "Set up Ubuntu and Apple Silicon from shared dotfiles"
git push origin main
```

## Install on an Apple Silicon Mac

Run `xcode-select --install` and finish the installation. Once main has the
tested changes, clone into an absent or empty ~/.config. If it already has
files, review and merge them separately before running setup. For a private
repository, authenticate with GitHub first.

```bash
git clone --branch main https://github.com/flaviomdutra/dotfiles.git ~/.config &&
  bash ~/.config/setup.sh &&
  bash ~/.config/setup.sh check
```

## What setup does

The installer runs Homebrew and Herdr installers from their official sites,
uses sudo for Ubuntu dependencies and leaves Bash and Zsh profiles alone.
Fish loads Homebrew from its platform-specific path. Brew Bundle installs and upgrades the listed tools.
An existing external Codex stays under its current manager. Mise installs
the runtimes in mise/config.toml and upgrades floating versions. The first
Neovim setup restores the plugin lockfile. Lazy’s LuaRocks integration is
disabled because the current plugins do not require it.

## Neovim tools

After the initial setup, use these commands to install missing tools and
verify package receipts and language server executables without running
the full installer.

```bash
bash ~/.config/setup.sh tools
bash ~/.config/setup.sh check
```

Mason manages Java (JDTLS, debugger and tests), Go, Python, Lua, Markdown
and shell formatting. If Eclipse returns HTTP 404 or 410 for Mason’s
JDTLS snapshot, setup uses the filename from Eclipse’s latest.txt for
that run only. The fallback may install a newer development snapshot.
Use `:MasonLog` for installation errors and `:checkhealth vim.lsp` in an
open project to inspect running servers. Inline graphics and remote plugin
providers are optional.

To try Fish, run `/home/linuxbrew/.linuxbrew/bin/fish` on Ubuntu or
`/opt/homebrew/bin/fish` on macOS. Optionally make it the login
shell with `bash ~/.config/setup.sh shell`, then log out and back in.

Ghostty and fonts install via Homebrew on macOS. On WSL, install JetBrainsMono
Nerd Font on Windows too and select it in Windows Terminal. Optional WSLg
Ghostty install uses `sudo snap install ghostty --classic`. Command-key
bindings in ghostty/config are designed for macOS.

## Updates

```bash
bash ~/.config/setup.sh update
```

This upgrades older managed Mason tools using the registry and runs Lazy sync to update plugins, backing up
the previous lockfile under ~/.local/state/dotfiles. Review git diff afterward.
It does not pull Git changes, upgrade the entire OS or update external Codex.
