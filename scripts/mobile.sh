# Optional Apple Silicon setup. Project Mise tasks own native SDK requirements.
ios_device() {
  # Prefer a running iPhone, then reuse one from an installed iOS runtime.
  xcrun simctl list devices available --json | jq -er '
    [.devices | to_entries[] | select(.key | contains(".iOS-")) | .value[]
      | select(.name | startswith("iPhone"))]
    | sort_by(.state == "Booted") | last | .udid // empty' ||
    die "Install one iOS runtime and create an iPhone simulator in Xcode."
}

start_ios() {
  local device
  device=$(ios_device)
  xcrun simctl bootstatus "$device" -b
  open -a Simulator
}

android_device_exists() {
  "$ANDROID_HOME/emulator/emulator" -list-avds | grep -Fx "$avd" >/dev/null
}

install_android() {
  local image="system-images;android-36;google_apis;arm64-v8a"
  mkdir -p "$ANDROID_HOME"
  mise exec -- bash -ec '[[ $ANDROID_HOME == "$1" ]]' bash "$ANDROID_HOME" ||
    die "The project selected a different Android SDK location."
  # Keep license acceptance interactive and let the project pin NDK/build tools.
  mise run android:licenses
  mise run android:sdk
  mise exec -- sdkmanager --sdk_root="$ANDROID_HOME" emulator
  if ! android_device_exists; then
    mise exec -- sdkmanager --sdk_root="$ANDROID_HOME" "$image"
    # avdmanager infers the SDK root from the tools directory, which Mise keeps separately.
    AVDMANAGER_OPTS="${AVDMANAGER_OPTS:-} -Dcom.android.sdkmanager.toolsdir=\"$ANDROID_HOME/cmdline-tools/latest\"" \
      mise exec -- avdmanager create avd --name "$avd" --package "$image" --device pixel_6 <<< no
  fi
}

check_android() {
  [[ -x $ANDROID_HOME/emulator/emulator ]] || die "Run mobile android first."
  android_device_exists || die "Missing Android virtual device: $avd"
  "$ANDROID_HOME/emulator/emulator" -accel-check
}

setup_mobile() {
  if [[ $platform != macos ]]; then
    echo "Mobile setup is macOS-only. Skipping."
    return
  fi
  local mode=${1:-install} target=${2:-both} avd=${ANDROID_AVD_NAME:-Pixel_API_36_ARM64}
  local -a tools=(node yarn)
  case "$*" in
    "") ;;
    ios|android) target=$mode; mode=install ;;
    check|"check ios"|"check android"|"start ios"|"start android") ;;
    *) die "Usage: bash ~/.config/setup.sh mobile [ios|android|check [ios|android]|start ios|start android]" ;;
  esac

  cd "$start_dir"
  export ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
  export ANDROID_SDK_ROOT="$ANDROID_HOME"
  if [[ $mode == start ]]; then
    if [[ $target == ios ]]; then
      start_ios
    else
      check_android
      exec "$ANDROID_HOME/emulator/emulator" -avd "$avd" -no-snapshot
    fi
    return
  fi

  [[ -f mise.toml ]] || die "Run from the trusted mobile project root."
  if [[ $target != android ]]; then
    [[ -d ios ]] || die "Missing ios/ directory."
    xcodebuild -version || die "Install and select full Xcode first."
    ios_device >/dev/null
    tools+=(ruby gem:cocoapods cmake)
  fi
  if [[ $target != ios ]]; then
    [[ -d android ]] || die "Missing android/ directory."
    tools+=(java android-sdk)
  fi

  # Avoid fetching the other platform's tools when invoking project tasks.
  export MISE_AUTO_INSTALL=false MISE_EXEC_AUTO_INSTALL=false
  if [[ $mode == install ]]; then
    brew list --versions watchman >/dev/null 2>&1 || brew install watchman
    mise install "${tools[@]}"
    if [[ $target != ios ]]; then install_android; fi
  fi
  if [[ $target != ios ]]; then
    check_android
    mise run android:doctor
  fi
  if [[ $target != android ]]; then mise run ios:doctor; fi
}
