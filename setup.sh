#!/usr/bin/env bash
# Compatible with macOS Bash 3.2.
set -euo pipefail
root=$(cd "$(dirname "$0")" && pwd -P)
die() { echo "$*" >&2; exit 1; }
case ${1:-install} in
  install|update|tools|check|shell) action=${1:-install} ;;
  *) die 'Usage: bash setup.sh [install|update|tools|check|shell]' ;;
esac
[[ $root == "$(cd "$HOME/.config" && pwd -P)" ]] || die 'Place the dotfiles in ~/.config first.'
cd "$HOME"
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) prefix=/opt/homebrew ;;
  Linux-x86_64)
    grep -q '^ID=ubuntu$' /etc/os-release || die 'Expected Ubuntu.'
    prefix=/home/linuxbrew/.linuxbrew ;;
  *) die 'Use native Apple Silicon macOS or x86_64 Ubuntu.' ;;
esac
export PATH="$HOME/.local/bin:$prefix/bin:$prefix/sbin:$PATH"
mason_tools() {
  mise exec -- nvim --headless -u NONE -i NONE -l "$root/nvim/setup-tools.lua" "$1"
}
check() {
  "$prefix/bin/fish" -ic '
    set failed 0
    for tool in fish bat fd rg fzf zoxide starship mise nvim lazygit tree-sitter herdr codex go gradle java node python
      command -s $tool; or begin
        echo Missing $tool
        set failed 1
      end
    end
    mise ls; or set failed 1
    bat --list-themes | string match "*Catppuccin Mocha*"; or set failed 1
    exit $failed'
  "$prefix/bin/nvim" --headless -u NONE -i NONE -l "$root/nvim/setup-tools.lua" check
}
case $action in
  check) check; exit ;;
  tools) mason_tools install; exit ;;
  shell)
    fish_path=$prefix/bin/fish
    [[ -x $fish_path ]] || die 'Install Fish first.'
    grep -Fxq "$fish_path" /etc/shells || printf '%s\n' "$fish_path" | sudo tee -a /etc/shells
    chsh -s "$fish_path"
    exit ;;
esac
if [[ $prefix == /opt/homebrew ]]; then
  xcode-select -p >/dev/null 2>&1 || die 'Run xcode-select --install and wait for it to finish.'
else
  sudo apt-get update
  sudo apt-get install -y build-essential procps curl file git ca-certificates unzip zip xz-utils zstd fontconfig wl-clipboard python3-venv libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libffi-dev liblzma-dev libncurses-dev
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [[ ! -x $prefix/bin/brew ]]; then
  curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$tmp/brew.sh"
  /bin/bash "$tmp/brew.sh"
fi
eval "$("$prefix/bin/brew" shellenv bash)"
brew update
if command -v codex >/dev/null && ! brew list --cask codex >/dev/null 2>&1; then
  export EXTERNAL_CODEX=1
fi
brew bundle install --file="$root/Brewfile"
bat cache --build
mise install
mise upgrade
mkdir -p "$HOME/.local/bin"
curl -fsSL https://herdr.dev/install.sh -o "$tmp/herdr.sh"
sh "$tmp/herdr.sh"
if [[ $prefix != /opt/homebrew ]]; then
  fonts=$HOME/.local/share/fonts/JetBrainsMono
  mkdir -p "$fonts"
  curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip -o "$tmp/font.zip"
  unzip -oq "$tmp/font.zip" '*.ttf' -d "$fonts"
  fc-cache -f "$fonts"
fi
if [[ $action == update ]]; then
  mkdir -p "$HOME/.local/state/dotfiles"
  cp -p "$root/nvim/lazy-lock.json" "$HOME/.local/state/dotfiles/lazy-lock-$(date +%Y%m%d-%H%M%S).json"
  mise exec -- nvim --headless '+Lazy! sync' +qa
else
  mise exec -- nvim --headless '+Lazy! restore' +qa
fi
mason_tools "$action"
check
