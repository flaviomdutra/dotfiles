%w[fish bat fd ripgrep fzf zoxide starship mise neovim lazygit tree-sitter-cli].each do |tool|
  brew tool
end

cask "codex" unless ENV["EXTERNAL_CODEX"] == "1"

if OS.mac?
  cask "ghostty", greedy: true
  cask "font-jetbrains-mono"
  cask "font-jetbrains-mono-nerd-font"
end
