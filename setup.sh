#!/usr/bin/env bash
# Compatible with the system Bash on Apple Silicon macOS.
set -euo pipefail
die() { echo "$*" >&2; exit 1; }
root=$(cd "$(dirname "$0")" && pwd -P)
[[ $root == "$(cd "$HOME/.config" && pwd -P)" ]] || die "Place the dotfiles in ~/.config first."
start_dir=$PWD
cd "$HOME"

case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) platform=macos; prefix=/opt/homebrew ;;
  Linux-x86_64)
    grep -q '^ID=ubuntu$' /etc/os-release || die "Expected Ubuntu."
    platform=ubuntu
    prefix=/home/linuxbrew/.linuxbrew ;;
  *) die "Use native Apple Silicon macOS or x86_64 Ubuntu." ;;
esac
export PATH="$HOME/.local/bin:$prefix/bin:$prefix/sbin:$PATH"

# shellcheck source-path=SCRIPTDIR
source "$root/scripts/common.sh"
source "$root/scripts/mobile.sh"
source "$root/scripts/git.sh"
source "$root/scripts/aws.sh"
source "$root/scripts/check.sh"
if [[ $platform == macos ]]; then
  source "$root/scripts/macos.sh"
else
  source "$root/scripts/ubuntu.sh"
fi

action=${1:-install}
case $action in
  install|update)
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    platform_dependencies
    install_packages
    install_fonts
    configure_git
    configure_codex
    setup_editor
    check ;;
  git) configure_git ;;
  codex) configure_codex ;;
  aws) configure_aws "${2:-}" ;;
  tools) mason_tools install ;;
  mobile) shift; setup_mobile "$@" ;;
  shell) configure_shell ;;
  check) check ;;
  *) die "Usage: bash setup.sh [install|update|check|git|codex|aws [add|list]|tools|mobile [android|ios|check|start PLATFORM]|shell]" ;;
esac
