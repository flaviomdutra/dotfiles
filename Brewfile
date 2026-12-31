# Shell and navigation
%w[fish bat fd ripgrep fzf zoxide starship direnv btop].each { |name| brew name }

# Development and infrastructure
%w[mise neovim lazygit tree-sitter-cli gh jq yq shellcheck awscli opentofu].each { |name| brew name }
%w[kubernetes-cli helm libpq].each { |name| brew name }
brew "icu4c" if OS.linux? # Marksman

cask "codex" unless ENV["EXTERNAL_CODEX"] == "1"

if OS.mac?
  cask "bruno", greedy: true
  cask "dbeaver-community", greedy: true
  cask "ghostty", greedy: true
  cask "font-jetbrains-mono"
  cask "font-jetbrains-mono-nerd-font"
end
