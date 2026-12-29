platform_dependencies() {
  sudo apt-get update
  sudo apt-get install -y build-essential procps curl file git ca-certificates unzip zip xz-utils zstd fontconfig wl-clipboard python3-venv libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev libffi-dev liblzma-dev libncurses-dev
}

install_fonts() {
  local fonts
  fonts=$HOME/.local/share/fonts/JetBrainsMono
  mkdir -p "$fonts"
  curl -fL https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip -o "$tmp/font.zip"
  unzip -oq "$tmp/font.zip" '*.ttf' -d "$fonts"
  fc-cache -f "$fonts"
}
