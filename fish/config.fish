alias vim="nvim"
alias cat="bat"
alias grep="rg"

for prefix in /opt/homebrew /home/linuxbrew/.linuxbrew
    if test -x $prefix/bin/brew
        fish_add_path -g $prefix/bin $prefix/sbin $prefix/opt/libpq/bin
    end
end
# Prefer Homebrew's kubectl over Docker Desktop's bundled copy.
fish_add_path -g --append --move "$HOME/.docker/bin"
fish_add_path -g "$HOME/.local/bin"

set -gx EDITOR nvim
status is-interactive; or return

set -x STARSHIP_CONFIG ~/.config/starship/starship.toml
command -q starship; and starship init fish | source

set -gx BAT_THEME "Catppuccin Mocha"
set -gx FZF_CTRL_T_OPTS "--style full --walker-skip .git,node_modules,target --preview 'bat -n --color=always {}' --bind 'ctrl-/:change-preview-window(down|hidden|)'"
command -q fzf; and fzf --fish | source

command -q mise; and mise activate fish | source
command -q zoxide; and zoxide init fish | source

command -q direnv; and direnv hook fish | source
