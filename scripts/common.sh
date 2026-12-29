mason_tools() {
  mise exec -- nvim --headless -u NONE -i NONE -l "$root/nvim/setup-tools.lua" "$1"
  mise exec -- nvim --headless '+lua require("nvim-treesitter").install({"terraform","hcl","dockerfile","json5","css","sql"}):wait(120000)' +qa
}

install_packages() {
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
}

setup_editor() {
  if [[ $action == update ]]; then
    mkdir -p "$HOME/.local/state/dotfiles"
    cp -p "$root/nvim/lazy-lock.json" "$HOME/.local/state/dotfiles/lazy-lock-$(date +%Y%m%d-%H%M%S).json"
    mise exec -- nvim --headless '+Lazy! sync' +qa
  else
    mise exec -- nvim --headless '+Lazy! restore' +qa
  fi
  mason_tools "$action"
}

configure_codex() {
  local target="$HOME/.codex/AGENTS.md"
  mkdir -p "$HOME/.codex"
  if [[ ! -e $target && ! -L $target ]]; then
    ln -s "$root/codex/AGENTS.md" "$target"
  elif [[ ! $target -ef "$root/codex/AGENTS.md" ]]; then
    die "Existing $target preserved. Merge your instructions before linking."
  fi
}

configure_shell() {
  local fish_path=$prefix/bin/fish
  [[ -x $fish_path ]] || die "Install Fish first."
  grep -Fxq "$fish_path" /etc/shells || printf '%s\n' "$fish_path" | sudo tee -a /etc/shells
  chsh -s "$fish_path"
}
