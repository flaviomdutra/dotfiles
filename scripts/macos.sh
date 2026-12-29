platform_dependencies() {
  xcode-select -p >/dev/null 2>&1 || die 'Run xcode-select --install and wait for it to finish.'
}

# Font casks are in Brewfile.
install_fonts() { :; }
