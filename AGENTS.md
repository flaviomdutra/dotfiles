# Repository Guidelines

## Project Structure

This repository lives at `~/.config` and supports Ubuntu x86_64 (including WSL2) and Apple Silicon macOS. `setup.sh` dispatches commands to Bash functions in `scripts/`. Keep shared installation logic in `common.sh` and OS dependencies in `ubuntu.sh` or `macos.sh`.

Manage Homebrew packages in `Brewfile` and global runtimes in `mise/config.toml`. Place Fish functions in `fish/functions/`, LazyVim plugin specs in `nvim/lua/plugins/`, and Mason tool checks in `nvim/setup-tools.lua`. Theme assets live in `bat/themes/`. The separate `codex/AGENTS.md` supplies global Codex preferences.

## Development and Validation

Run these commands from the repository root.

- `bash setup.sh check` verifies the installed shell tools, Git identity, Codex link, and Mason packages.
- `shellcheck -x -P . -S warning setup.sh` checks Bash code, including sourced modules.
- `fish -n fish/functions/awsenv.fish` parses a Fish file. Repeat for each changed file.
- `git diff --check` catches whitespace errors.

There is no dedicated test suite or coverage threshold. Test changed commands on the affected platforms and repeat installation steps to check for duplicate entries or downloads. Report any untested platform. The full installer changes the machine. Run mobile setup only from a trusted mobile project on macOS.

## Coding Style

Keep scripts compatible with Bash 3.2. Use two spaces for Bash and Lua, four for Fish, and descriptive snake_case function names. Match Fish filenames to function names. Format Lua with StyLua using `nvim/stylua.toml` and its 120-column limit.

## Commits and Pull Requests

Recent commits use short imperative subjects such as “Install Bruno with Homebrew on macOS.” Keep changes focused. Describe the affected platforms, commands tested, and any manual setup steps. Link related issues when available.

## Privacy

Review `git status -uall` before staging. Explicitly allow new shared paths in `.gitignore`. Keep personal Git settings, company identifiers, AWS profiles, credentials, and tokens out of commits.
