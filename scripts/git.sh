configure_git() {
  local file="$root/git/config" name email
  if ! git config --file "$file" --get-all include.path | grep -Fxq preferences; then
    git config --file "$file" --add include.path preferences
  fi
  name=$(git config --global --includes --get user.name || true)
  email=$(git config --global --includes --get user.email || true)
  if [[ -z $name || -z $email ]]; then
    [[ -t 0 ]] || die "Run bash ~/.config/setup.sh git interactively."
    if [[ -z $name ]]; then
      read -r -p "Git author name: " name
      [[ -n $name ]] || die "Missing name"
      git config --file "$file" user.name "$name"
    fi
    if [[ -z $email ]]; then
      read -r -p "Git author email: " email
      [[ -n $email ]] || die "Missing email"
      git config --file "$file" user.email "$email"
    fi
  fi
  git var GIT_AUTHOR_IDENT >/dev/null
  echo "Git identity and preferences configured."
}
