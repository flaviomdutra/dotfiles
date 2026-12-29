check() {
  [[ "$root/codex/AGENTS.md" -ef "$HOME/.codex/AGENTS.md" ]] || die "Run bash ~/.config/setup.sh codex"
  git var GIT_AUTHOR_IDENT >/dev/null || die "Run bash ~/.config/setup.sh git to set your Git identity."
  "$prefix/bin/fish" -ic '
    set failed 0
    for tool in fish bat fd rg fzf zoxide starship mise nvim lazygit tree-sitter herdr codex go gradle java node python gh jq yq shellcheck direnv aws tofu btop kubectl helm psql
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
